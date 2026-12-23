import Foundation

enum MachOInspector {
    struct Slice {
        let architecture: String
        let platforms: Set<String>
    }

    static func inspect(_ data: Data) throws -> [Slice] {
        let magic = try word(at: 0, in: data, littleEndian: false)
        switch magic {
        case 0xcafebabe, 0xcafebabf, 0xbebafeca, 0xbfbafeca:
            let littleEndian = magic == 0xbebafeca || magic == 0xbfbafeca
            let wide = magic == 0xcafebabf || magic == 0xbfbafeca
            let count = try word(at: 4, in: data, littleEndian: littleEndian)
            let stride = wide ? 32 : 20
            guard (1...32).contains(count), data.count >= 8 + Int(count) * stride else { throw invalid }
            let tableEnd = 8 + Int(count) * stride
            var ranges: [Range<Int>] = []
            return try (0..<Int(count)).map { index in
                let base = 8 + index * stride
                let cpu = try word(at: base, in: data, littleEndian: littleEndian)
                let offset = try integer(at: base + 8, wide: wide, in: data, littleEndian: littleEndian)
                let length = try integer(at: base + (wide ? 16 : 12), wide: wide, in: data, littleEndian: littleEndian)
                guard offset >= tableEnd, offset <= data.count, length > 0, length <= data.count - offset else { throw invalid }
                let range = offset..<(offset + length)
                guard !ranges.contains(where: { $0.overlaps(range) }) else { throw invalid }
                ranges.append(range)
                return try inspectSlice(in: data, range: range, expectedCPU: cpu)
            }
        default:
            return [try inspectSlice(in: data, range: 0..<data.count)]
        }
    }

    private static let invalid = ArchiveInspectionError.invalid("Exécutable Mach-O invalide ou incomplet.")

    private static func inspectSlice(in data: Data, range: Range<Int>, expectedCPU: UInt32? = nil) throws -> Slice {
        guard range.count >= 28 else { throw invalid }
        let start = range.lowerBound
        let magic = try word(at: start, in: data, littleEndian: false)
        guard [0xcefaedfe, 0xcffaedfe, 0xfeedface, 0xfeedfacf].contains(magic) else { throw invalid }
        let littleEndian = magic == 0xcefaedfe || magic == 0xcffaedfe
        let headerSize = magic == 0xcffaedfe || magic == 0xfeedfacf ? 32 : 28
        func field(_ offset: Int) throws -> UInt32 {
            try word(at: start + offset, in: data, littleEndian: littleEndian)
        }

        let cpu = try field(4)
        guard expectedCPU == nil || cpu == expectedCPU, try field(12) == 2 else { throw invalid }
        let count = Int(try field(16))
        let commandBytes = Int(try field(20))
        guard range.count >= headerSize, commandBytes <= range.count - headerSize,
              count <= commandBytes / 8 else { throw invalid }

        let end = headerSize + commandBytes
        var position = headerSize
        var platforms = Set<String>()
        for _ in 0..<count {
            guard position <= end - 8 else { throw invalid }
            let command = try field(position)
            let size = Int(try field(position + 4))
            guard size >= 8, size.isMultiple(of: 4), size <= end - position else { throw invalid }
            switch command {
            case 0x32: // LC_BUILD_VERSION
                guard size >= 24 else { throw invalid }
                let tools = Int(try field(position + 20))
                guard tools <= (size - 24) / 8 else { throw invalid }
                let platform = try field(position + 8)
                platforms.insert(platformName(platform))
            case 0x25, 0x30: // LC_VERSION_MIN_IPHONEOS / LC_VERSION_MIN_WATCHOS
                guard size >= 16 else { throw invalid }
                // The legacy commands don't identify simulators independently of CPU type.
                platforms.insert("Plateforme historique indéterminée")
            default:
                break
            }
            position += size
        }
        guard position == end else { throw invalid }
        return Slice(architecture: architectureName(cpu), platforms: platforms)
    }

    private static func integer(at offset: Int, wide: Bool, in data: Data, littleEndian: Bool) throws -> Int {
        let first = try word(at: offset, in: data, littleEndian: littleEndian)
        guard wide else { return Int(first) }
        let second = try word(at: offset + 4, in: data, littleEndian: littleEndian)
        let high = littleEndian ? second : first
        let low = littleEndian ? first : second
        guard let value = Int(exactly: (UInt64(high) << 32) | UInt64(low)) else { throw invalid }
        return value
    }

    private static func word(at offset: Int, in data: Data, littleEndian: Bool) throws -> UInt32 {
        guard offset >= 0, offset <= data.count - 4 else { throw invalid }
        let start = data.startIndex + offset
        let bytes = data[start..<(start + 4)]
        return littleEndian
            ? bytes.reversed().reduce(0) { ($0 << 8) | UInt32($1) }
            : bytes.reduce(0) { ($0 << 8) | UInt32($1) }
    }

    private static func architectureName(_ cpu: UInt32) -> String {
        switch cpu {
        case 0x0200000c: "arm64_32"
        case 0x0100000c: "arm64"
        case 12: "arm"
        case 0x01000007: "x86_64"
        default: "cpu-\(cpu)"
        }
    }

    private static func platformName(_ platform: UInt32) -> String {
        switch platform {
        case 1: "MacOSX"
        case 2: "iPhoneOS"
        case 3: "AppleTVOS"
        case 4: "WatchOS"
        case 6: "Mac Catalyst"
        case 7: "iPhoneSimulator"
        case 8: "AppleTVSimulator"
        case 9: "WatchSimulator"
        case 11: "XROS"
        case 12: "XRSimulator"
        default: "Plateforme \(platform)"
        }
    }
}
