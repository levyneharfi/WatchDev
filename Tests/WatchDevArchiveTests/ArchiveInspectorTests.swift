import Foundation
import XCTest
import ZIPFoundation
@testable import WatchDevArchive

final class ArchiveInspectorTests: XCTestCase {
    func testUnsafePaths() {
        for path in ["../escape", "/absolute", "a/../b", "a\\b", "a//b", "C:/b", "a/./b"] {
            XCTAssertThrowsError(try ArchiveInspector.validate(path: path), path)
        }
        XCTAssertNoThrow(try ArchiveInspector.validate(path: "Payload/Test.app/Info.plist"))
    }

    func testMachOArchitectures() throws {
        let arm = Data([0xcf, 0xfa, 0xed, 0xfe, 0x0c, 0, 0, 2] + Array(repeating: 0, count: 24))
        XCTAssertEqual(try MachOInspector.architectures(in: arm), ["arm64_32"])
        XCTAssertThrowsError(try MachOInspector.architectures(in: Data([1, 2, 3])))
        XCTAssertThrowsError(try MachOInspector.architectures(in: Data(repeating: 0, count: 32)))
    }

    func testWatchApplicationAndIOSArchive() throws {
        for platform in ["WatchOS", "iPhoneOS"] {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".zip")
            defer { try? FileManager.default.removeItem(at: url) }
            do {
                let archive = try Archive(url: url, accessMode: .create)
                let plist: [String: Any] = ["CFBundleIdentifier": "org.watchdev.test", "CFBundleExecutable": "Test", "CFBundleSupportedPlatforms": [platform], "MinimumOSVersion": "10.0"]
                let plistData = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
                let binary = Data([0xcf, 0xfa, 0xed, 0xfe, 0x0c, 0, 0, 2] + Array(repeating: 0, count: 24))
                for (path, data) in [("Payload/Test.app/Info.plist", plistData), ("Payload/Test.app/Test", binary)] {
                    try archive.addEntry(with: path, type: .file, uncompressedSize: Int64(data.count), provider: { offset, size in
                        data.subdata(in: Int(offset)..<Int(offset) + size)
                    })
                }
            }
            let result = try ArchiveInspector().inspect(url: url)
            XCTAssertEqual(result.apps.count, 1)
            XCTAssertEqual(result.apps[0].isWatchOS, platform == "WatchOS")
            XCTAssertEqual(result.apps[0].minimumOSVersion, "10.0")
            if platform == "iPhoneOS" { XCTAssertTrue(result.warnings.contains(where: { $0.contains("Aucun composant watchOS") })) }
        }
    }

    func testRejectsUnsafeArchiveEntries() throws {
        for (path, type) in [("../outside", Entry.EntryType.file), ("link", Entry.EntryType.symlink)] {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".zip")
            defer { try? FileManager.default.removeItem(at: url) }
            do {
                let archive = try Archive(url: url, accessMode: .create)
                let data = Data("target".utf8)
                try archive.addEntry(with: path, type: type, uncompressedSize: Int64(data.count)) { offset, size in
                    data.subdata(in: Int(offset)..<Int(offset) + size)
                }
            }
            XCTAssertThrowsError(try ArchiveInspector().inspect(url: url))
        }
    }

    func testCorruptArchive() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        try Data("corrupt".utf8).write(to: url)
        XCTAssertThrowsError(try ArchiveInspector().inspect(url: url))
    }
}
