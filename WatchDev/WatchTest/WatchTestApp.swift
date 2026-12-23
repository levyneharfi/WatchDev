import SwiftUI
import WatchConnectivity
import WatchKit

@main
struct WatchTestApp: App {
    @State private var responder = TestResponder()

    var body: some Scene {
        WindowGroup {
            TestCounterView()
                .task { responder.activate() }
        }
    }
}

struct TestCounterView: View {
    @AppStorage("counter") private var counter = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text("WatchDev Test actif")
                    .font(.headline)
                Text(counter.formatted())
                    .font(.title2.monospacedDigit())
                    .accessibilityLabel("Compteur, \(counter)")
                Button("Incrémenter", systemImage: "plus") {
                    if counter < Int.max { counter += 1 }
                }
                Text("Version \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—")")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
        }
    }
}

@MainActor
private final class TestResponder: NSObject, WCSessionDelegate {
    func activate() {
        #if WATCHDEV_WATCH_COMPANION
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
        #endif
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {}

    nonisolated func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any],
        replyHandler: @escaping ([String: Any]) -> Void
    ) {
        guard message["action"] as? String == "watchdev.ping.v1",
              let id = message["id"] as? String, UUID(uuidString: id) != nil else {
            replyHandler([:])
            return
        }
        Task { @MainActor in
            let device = WKInterfaceDevice.current()
            replyHandler([
                "action": "watchdev.ping.v1",
                "id": id,
                "model": device.model,
                "watchOS": device.systemVersion,
                "appVersion": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
            ])
        }
    }
}
