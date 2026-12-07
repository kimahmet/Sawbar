import SwiftUI
import ArcadeCore

/// Plain class mutated from inside Canvas each frame; TimelineView drives redraws, so no observation needed.
@MainActor final class GameSession {
    enum Phase { case ready, playing, paused, over }

    let kind: GameKind
    private(set) var game: any SawGame
    private(set) var phase = Phase.ready
    private var last: Date?
    private var overAt = Date.distantPast

    init(kind: GameKind) {
        self.kind = kind
        game = kind.make()
    }

    func tap() {
        switch phase {
        case .ready, .paused: phase = .playing
        case .playing: game.tap()
        case .over:
            guard Date().timeIntervalSince(overAt) > 0.5 else { return } // don't restart from a panic-tap
            game = kind.make()
            phase = .playing
        }
    }

    func advance(to now: Date) {
        defer { last = now }
        guard let last, phase == .playing else { return }
        var dt = now.timeIntervalSince(last)
        // A long gap means the menu was closed: pause instead of teleporting into a saw.
        if dt > 0.25 { phase = .paused; return }
        while dt > 0, !game.isOver {
            let h = min(dt, 1.0 / 120) // fixed substeps: no tunnelling at low frame rates
            game.step(h)
            dt -= h
        }
        if game.isOver {
            phase = .over
            overAt = now
            Scores.record(game.score, for: kind)
        }
    }
}

struct GameView: View {
    @State private var session: GameSession
    @FocusState private var focused: Bool

    init(kind: GameKind) { _session = State(initialValue: GameSession(kind: kind)) }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                session.advance(to: timeline.date)
                draw(&ctx, size: size, time: timeline.date.timeIntervalSinceReferenceDate)
            }
        }
        .contentShape(.rect)
        .onTapGesture { session.tap() }
        .focusable()
        .focused($focused)
        .focusEffectDisabled()
        .onKeyPress(.space) { session.tap(); return .handled }
        .onKeyPress(.upArrow) { session.tap(); return .handled }
        .onAppear { focused = true }
        .accessibilityElement()
        .accessibilityLabel("\(session.kind.title) game")
        .accessibilityHint("\(session.kind.hint). Press Space or click.")
        .accessibilityAddTraits(.allowsDirectInteraction)
    }

    private func draw(_ ctx: inout GraphicsContext, size: CGSize, time: Double) {
        let s = min(size.width / worldWidth, size.height / worldHeight)
        ctx.translateBy(x: (size.width - worldWidth * s) / 2, y: (size.height - worldHeight * s) / 2)
        ctx.scaleBy(x: s, y: s)

        let game = session.game
        for guide in game.guides {
            switch guide {
            case .line(let y):
                ctx.stroke(Path { $0.move(to: .init(x: 0, y: y)); $0.addLine(to: .init(x: worldWidth, y: y)) },
                           with: .style(.tertiary), lineWidth: 1.5)
            case .ring(let x, let y, let r):
                ctx.stroke(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)),
                           with: .style(.tertiary), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            }
        }

        for saw in game.saws {
            ctx.fill(sawPath(saw, spin: time * (saw.vx <= 0 ? -9 : 9)), with: .style(.primary), style: FillStyle(eoFill: true))
        }

        let p = game.player
        ctx.fill(Path(roundedRect: CGRect(x: p.x, y: p.y, width: p.w, height: p.h), cornerRadius: 3), with: .style(.tint))

        ctx.draw(Text("\(game.score)").font(.system(size: 13, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.secondary),
                 at: CGPoint(x: worldWidth - 10, y: 12), anchor: .topTrailing)

        let banner: String? = switch session.phase {
        case .ready: "\(session.kind.hint) — Space or click"
        case .paused: "Paused — Space to resume"
        case .over: "Score \(game.score) — Space to retry"
        case .playing: nil
        }
        if let banner {
            ctx.draw(Text(banner).font(.system(size: 13, weight: .medium)),
                     at: CGPoint(x: worldWidth / 2, y: worldHeight / 2 - 30))
        }
    }

    private func sawPath(_ saw: Saw, spin: Double) -> Path {
        Path { p in
            let teeth = 10
            for i in 0..<(teeth * 2) {
                let a = spin + Double(i) * .pi / Double(teeth)
                let r = i.isMultiple(of: 2) ? saw.r : saw.r * 0.72
                let pt = CGPoint(x: saw.x + cos(a) * r, y: saw.y + sin(a) * r)
                i == 0 ? p.move(to: pt) : p.addLine(to: pt)
            }
            p.closeSubpath()
            let hub = saw.r * 0.25
            p.addEllipse(in: CGRect(x: saw.x - hub, y: saw.y - hub, width: 2 * hub, height: 2 * hub))
        }
    }
}
