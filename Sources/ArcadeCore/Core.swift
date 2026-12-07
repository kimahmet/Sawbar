import Foundation

/// All games simulate in a fixed 320×180 world (y grows downward); the view scales it.
public let worldWidth = 320.0
public let worldHeight = 180.0

public struct Box: Equatable, Sendable {
    public var x, y, w, h: Double // top-left origin
    public init(x: Double, y: Double, w: Double, h: Double) {
        self.x = x; self.y = y; self.w = w; self.h = h
    }
}

public struct Saw: Equatable, Sendable {
    public var x, y, r, vx, vy: Double
    public init(x: Double, y: Double, r: Double, vx: Double = 0, vy: Double = 0) {
        self.x = x; self.y = y; self.r = r; self.vx = vx; self.vy = vy
    }
}

/// Static scenery the renderer draws.
public enum Guide: Equatable, Sendable {
    case line(y: Double)
    case ring(x: Double, y: Double, r: Double)
}

public func circleHitsBox(_ s: Saw, _ b: Box) -> Bool {
    let nx = min(max(s.x, b.x), b.x + b.w)
    let ny = min(max(s.y, b.y), b.y + b.h)
    let dx = s.x - nx, dy = s.y - ny
    return dx * dx + dy * dy < s.r * s.r
}

/// A one-button game: dodge saws, `tap()` is the only input.
public protocol SawGame {
    init()
    var player: Box { get }
    var saws: [Saw] { get set }
    var guides: [Guide] { get }
    var score: Int { get }
    var isOver: Bool { get }
    mutating func tap()
    mutating func step(_ dt: Double)
}

extension SawGame {
    /// Forgiving hitbox: teeth and corners count less than they look.
    public var isHit: Bool {
        let b = Box(x: player.x + 2, y: player.y + 2, w: player.w - 4, h: player.h - 4)
        return saws.contains { circleHitsBox(Saw(x: $0.x, y: $0.y, r: $0.r * 0.85), b) }
    }

    mutating func moveSaws(_ dt: Double) {
        for i in saws.indices {
            saws[i].x += saws[i].vx * dt
            saws[i].y += saws[i].vy * dt
        }
        saws.removeAll { $0.x < -60 || $0.x > worldWidth + 80 || $0.y < -80 || $0.y > worldHeight + 80 }
    }
}

public enum GameKind: String, CaseIterable, Identifiable, Sendable {
    case runner, flip, orbit
    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .runner: "Jump"
        case .flip: "Flip"
        case .orbit: "Orbit"
        }
    }

    public var hint: String {
        switch self {
        case .runner: "Jump over the saws"
        case .flip: "Flip gravity"
        case .orbit: "Reverse direction"
        }
    }

    public func make() -> any SawGame {
        switch self {
        case .runner: SawRunner()
        case .flip: GravityFlip()
        case .orbit: Orbit()
        }
    }
}
