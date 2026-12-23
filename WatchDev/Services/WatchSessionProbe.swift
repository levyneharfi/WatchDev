import Foundation
import Observation
import WatchConnectivity
import WatchDevCore

@MainActor
@Observable
final class WatchSessionProbe: NSObject, WCSessionDelegate {
    private(set) var status = WatchStatus(session: .idle)
    private(set) var checkedAt: Date?
    private(set) var reply: WatchReply?
    private(set) var replyAt: Date?
    private(set) var error: String?
    private var requestID: String?
    private var activationDeadline: Task<Void, Never>?
    private var requestDeadline: Task<Void, Never>?

    var isPinging: Bool { requestID != nil }

    func refresh() {
        guard WCSession.isSupported() else {
            update(.unavailable)
            return
        }
        let session = WCSession.default
        session.delegate = self
        if session.activationState == .activated {
            activationDeadline?.cancel()
            readSession()
            return
        }

        update(.activating)
        session.activate()
        activationDeadline?.cancel()
        activationDeadline = Task {
            try? await Task.sleep(for: .seconds(12))
            guard !Task.isCancelled, status.session == .activating else { return }
            error = "La session n’a pas répondu dans le délai prévu."
            update(.failed)
        }
    }

    func ping() {
        guard !isPinging, status.reachable == .yes, WCSession.isSupported() else { return }
        let id = UUID().uuidString
        requestID = id
        error = nil
        reply = nil
        replyAt = nil

        WCSession.default.sendMessage(["action": WatchReply.action, "id": id]) { response in
            let reply = WatchReply(message: response, expectedID: id)
            Task { @MainActor in
                self.finishPing(id: id, reply: reply, failure: "La réponse du compagnon est invalide.")
            }
        } errorHandler: { _ in
            Task { @MainActor in
                self.finishPing(id: id, failure: "La montre ne répond plus. Ouvrez WatchDev Test sur la montre et réessayez.")
            }
        }
        requestDeadline = Task {
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled else { return }
            finishPing(id: id, failure: "Le compagnon n’a pas répondu dans le délai prévu.")
        }
    }

    private func finishPing(id: String, reply: WatchReply? = nil, failure: String) {
        guard requestID == id else { return }
        requestDeadline?.cancel()
        requestID = nil
        self.reply = reply
        replyAt = reply == nil ? nil : Date()
        error = reply == nil ? failure : nil
    }

    private func update(_ session: WatchStatus.Session) {
        status = WatchStatus(session: session)
        checkedAt = Date()
    }

    private func readSession() {
        let session = WCSession.default
        guard session.activationState == .activated else {
            update(.inactive)
            return
        }
        error = nil
        status = WatchStatus(
            session: .active,
            paired: session.isPaired,
            companionInstalled: session.isWatchAppInstalled,
            reachable: session.isReachable
        )
        checkedAt = Date()
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        let failed = error != nil || state != .activated
        Task { @MainActor in
            activationDeadline?.cancel()
            if failed {
                self.error = "WatchConnectivity n’a pas pu ouvrir la session."
                update(.failed)
            } else {
                readSession()
            }
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {
        Task { @MainActor in
            if let requestID {
                finishPing(id: requestID, failure: "La session a changé pendant le test.")
            }
            reply = nil
            replyAt = nil
            update(.inactive)
        }
    }

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        Task { @MainActor in refresh() }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in readSession() }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in
            if WCSession.default.activationState == .activated && !WCSession.default.isWatchAppInstalled {
                reply = nil
                replyAt = nil
            }
            readSession()
        }
    }
}
