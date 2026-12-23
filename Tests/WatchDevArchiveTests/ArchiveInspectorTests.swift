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

    func testMachOArchitecturesAndPlatform() throws {
        let slices = try MachOInspector.inspect(executable(platform: 4, cpu: 0x0200000c))
        XCTAssertEqual(slices.map(\.architecture), ["arm64_32"])
        XCTAssertEqual(slices.map(\.platforms), [["WatchOS"]])
        XCTAssertThrowsError(try MachOInspector.inspect(Data([1, 2, 3])))
        XCTAssertThrowsError(try MachOInspector.inspect(Data(repeating: 0, count: 32)))
    }

    private func executable(platform: UInt32, cpu: UInt32 = 0x0100000c) -> Data {
        // Thin executable, LC_BUILD_VERSION, no tool records.
        let words: [UInt32] = [0xfeedfacf, cpu, 0, 2, 1, 24, 0, 0, 0x32, 24, platform, 0x000a0000, 0x001a0000, 0]
        return Data(words.flatMap { value in
            (0..<4).map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
        })
    }

    func testWatchApplicationAndIOSArchive() throws {
        for (platform, machOPlatform, isWatchOS) in [
            ("WatchOS", UInt32(4), true), ("iPhoneOS", 2, false), ("WatchOS", 9, false)
        ] {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".zip")
            defer { try? FileManager.default.removeItem(at: url) }
            do {
                let archive = try Archive(url: url, accessMode: .create)
                let plist: [String: Any] = ["CFBundleIdentifier": "org.watchdev.test", "CFBundleExecutable": "Test", "CFBundleSupportedPlatforms": [platform], "MinimumOSVersion": "10.0"]
                let plistData = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
                let binary = executable(platform: machOPlatform)
                for (path, data) in [("Payload/Test.app/Info.plist", plistData), ("Payload/Test.app/Test", binary)] {
                    try archive.addEntry(with: path, type: .file, uncompressedSize: Int64(data.count), provider: { offset, size in
                        data.subdata(in: Int(offset)..<Int(offset) + size)
                    })
                }
            }
            let result = try ArchiveInspector().inspect(url: url)
            XCTAssertEqual(result.apps.count, 1)
            XCTAssertEqual(result.apps[0].isWatchOS, isWatchOS)
            XCTAssertEqual(result.apps[0].minimumOSVersion, "10.0")
            if !isWatchOS { XCTAssertTrue(result.warnings.contains(where: { $0.contains("Aucun composant watchOS") })) }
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
