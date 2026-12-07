import SwiftUI
import ArcadeCore

@main
struct SawbarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("Sawbar", systemImage: "gear.circle") {
            ContentView()
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // No Dock icon, even under `swift run` (the bundled app also sets LSUIElement).
        NSApp.setActivationPolicy(.accessory)
        LoginItem.askOnFirstLaunch(appName: "Sawbar")
    }
}

struct ContentView: View {
    @AppStorage("selectedGame") private var kind = GameKind.runner
    @State private var openAtLogin = LoginItem.isEnabled

    var body: some View {
        VStack(spacing: 10) {
            Picker("Game", selection: $kind) {
                ForEach(GameKind.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            GameView(kind: kind)
                .id(kind) // fresh game on switch
                .frame(width: 320, height: 180)
                .background(.fill.quaternary, in: .rect(cornerRadius: 14))
                .clipShape(.rect(cornerRadius: 14))

            HStack {
                BestScore(kind: kind)
                Spacer()
                Toggle("Open at Login", isOn: $openAtLogin)
                    .toggleStyle(.checkbox)
                    .font(.callout)
                    .onChange(of: openAtLogin) { _, on in LoginItem.set(on) }
                Button("Quit", systemImage: "power") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
                    .buttonStyle(.glass)
                    .labelStyle(.iconOnly)
                    .help("Quit Sawbar (⌘Q)")
            }
        }
        .padding(12)
    }
}

struct BestScore: View {
    @AppStorage private var best: Int
    init(kind: GameKind) { _best = AppStorage(wrappedValue: 0, Scores.key(kind)) }

    var body: some View {
        Label("Best \(best)", systemImage: "trophy")
            .font(.callout.monospacedDigit())
            .foregroundStyle(.secondary)
    }
}

enum Scores {
    static func key(_ kind: GameKind) -> String { "best.\(kind.rawValue)" }

    static func record(_ score: Int, for kind: GameKind) {
        let d = UserDefaults.standard
        if score > d.integer(forKey: key(kind)) { d.set(score, forKey: key(kind)) }
    }
}
