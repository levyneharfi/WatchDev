import Foundation

public enum WatchObservation: String, Sendable {
    case waiting = "En attente"
    case yes = "Oui"
    case no = "Non"
    case unavailable = "Indisponible"
}

public struct WatchStatus: Equatable, Sendable {
    public enum Session: String, Sendable {
        case idle = "En attente"
        case activating = "Activation en cours"
        case active = "Active"
        case inactive = "Inactive"
        case unavailable = "Indisponible"
        case failed = "Échec de l’activation"
    }

    public let session: Session
    public let paired: WatchObservation
    public let companionInstalled: WatchObservation
    public let reachable: WatchObservation

    public init(
        session: Session,
        paired: Bool = false,
        companionInstalled: Bool = false,
        reachable: Bool = false
    ) {
        self.session = session
        guard session == .active else {
            let observation: WatchObservation = [.idle, .activating].contains(session) ? .waiting : .unavailable
            self.paired = observation
            self.companionInstalled = observation
            self.reachable = observation
            return
        }
        self.paired = paired ? .yes : .no
        self.companionInstalled = paired ? (companionInstalled ? .yes : .no) : .unavailable
        self.reachable = paired && companionInstalled ? (reachable ? .yes : .no) : .unavailable
    }
}

public struct WatchReply: Equatable, Sendable {
    public static let action = "watchdev.ping.v1"

    public let model: String
    public let watchOSVersion: String
    public let appVersion: String

    public init?(message: [String: Any], expectedID: String) {
        guard message["action"] as? String == Self.action,
              message["id"] as? String == expectedID,
              let model = message["model"] as? String, Self.isShortText(model),
              let watchOSVersion = message["watchOS"] as? String, Self.isShortText(watchOSVersion),
              let appVersion = message["appVersion"] as? String, Self.isShortText(appVersion) else { return nil }
        self.model = model
        self.watchOSVersion = watchOSVersion
        self.appVersion = appVersion
    }

    private static func isShortText(_ value: String) -> Bool {
        !value.isEmpty && value.utf8.count <= 64 && !value.unicodeScalars.contains {
            CharacterSet.controlCharacters.contains($0)
        }
    }
}
