import XCTest
@testable import WatchDevCore

final class WatchStatusTests: XCTestCase {
    func testSessionInProgressDoesNotReportNoWatch() {
        let status = WatchStatus(session: .activating)
        XCTAssertEqual(status.paired, .waiting)
        XCTAssertEqual(status.reachable, .waiting)
    }

    func testPairingIsIndependentOfTestCompanion() {
        let status = WatchStatus(session: .active, paired: true)
        XCTAssertEqual(status.paired, .yes)
        XCTAssertEqual(status.companionInstalled, .no)
        XCTAssertEqual(status.reachable, .unavailable)
    }

    func testInstalledCompanionMayBeUnreachable() {
        let status = WatchStatus(session: .active, paired: true, companionInstalled: true)
        XCTAssertEqual(status.reachable, .no)
    }

    func testInvalidInactiveDataIsIgnored() {
        let status = WatchStatus(session: .inactive, paired: true, companionInstalled: true, reachable: true)
        XCTAssertEqual(status.paired, .unavailable)
        XCTAssertEqual(status.reachable, .unavailable)
    }

    func testReplyMustMatchRequestAndContainBoundedFields() {
        var message: [String: Any] = [
            "action": WatchReply.action,
            "id": "request-uuid",
            "model": "Apple Watch",
            "watchOS": "26.6",
            "appVersion": "0.1.0"
        ]
        XCTAssertEqual(WatchReply(message: message, expectedID: "request-uuid")?.watchOSVersion, "26.6")
        XCTAssertNil(WatchReply(message: message, expectedID: "other-request"))
        message["model"] = "Apple Watch\nFalse entry"
        XCTAssertNil(WatchReply(message: message, expectedID: "request-uuid"))
    }
}
