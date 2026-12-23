import Foundation

enum MachOInspector {
    static func architectures(in data: Data) throws -> [String] {
        guard data.count >= 8 else { throw ArchiveInspectionError.invalid("Exécutable Mach-O tronqué.") }
        func word(_ offset: Int, littleEndian: Bool) -> UInt32 {
            let bytes = data[offset..<offset + 4]
            return littleEndian ? bytes.reversed().reduce(0) { ($0 << 8) | UInt32($1) } : bytes.reduce(0) { ($0 << 8) | UInt32($1) }
        }
        func name(_ cpu: UInt32) -> String {
            switch cpu {
            case 0x0200000c: return "arm64_32"
            case 0x0100000c: return "arm64"
            case 12: return "arm"
            case 0x01000007: return "x86_64"
            default: return "cpu-\(cpu)"
            }
        }
        switch word(0, littleEndian: false) {
        case 0xcefaedfe, 0xcffaedfe:
            guard data.count >= 28 else { throw ArchiveInspectionError.invalid("En-tête Mach-O incomplet.") }
            return [name(word(4, littleEndian: true))]
        case 0xfeedface, 0xfeedfacf:
            guard data.count >= 28 else { throw ArchiveInspectionError.invalid("En-tête Mach-O incomplet.") }
            return [name(word(4, littleEndian: false))]
        case 0xcafebabe, 0xcafebabf:
            let count = Int(word(4, littleEndian: false))
            let stride = word(0, littleEndian: false) == 0xcafebabf ? 32 : 20
            guard count > 0, count <= 32, data.count >= 8 + count * stride else { throw ArchiveInspectionError.invalid("En-tête Mach-O universel invalide.") }
            return (0..<count).map { name(word(8 + $0 * stride, littleEndian: false)) }
        default: throw ArchiveInspectionError.invalid("Format exécutable Mach-O non reconnu.")
        }
    }
}
