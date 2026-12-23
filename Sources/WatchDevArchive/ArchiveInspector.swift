import Foundation
import ZIPFoundation

public struct ArchiveApplication: Codable, Sendable, Identifiable {
    public var id: String { path }
    public let name: String
    public let bundleIdentifier: String
    public let version: String
    public let minimumOSVersion: String?
    public let platform: String
    public let architectures: [String]
    public let path: String
    public let binaryPlatforms: [String]?
    public let companionBundleIdentifier: String?
    public let containsWatchDeviceSlice: Bool?

    public var isWatchOS: Bool {
        platform == "WatchOS" && containsWatchDeviceSlice == true
    }
}

public struct ArchiveReport: Codable, Sendable {
    public let apps: [ArchiveApplication]
    public let warnings: [String]
}

public enum ArchiveInspectionError: LocalizedError {
    case invalid(String)
    public var errorDescription: String? {
        switch self { case .invalid(let message): return message }
    }
}

/// Reads bounded entries in memory. No archive entry is written to the filesystem.
public struct ArchiveInspector: Sendable {
    public init() {}

    public func inspect(url: URL) throws -> ArchiveReport {
        let properties = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey])
        guard properties.isRegularFile == true, let size = properties.fileSize else {
            throw ArchiveInspectionError.invalid("Sélectionnez un fichier IPA ou ZIP.")
        }
        guard size <= 512 * 1024 * 1024 else { throw ArchiveInspectionError.invalid("Archive supérieure à 512 Mio.") }
        let archive = try Archive(url: url, accessMode: .read)
        var paths = Set<String>()
        var count = 0
        var total: UInt64 = 0
        for entry in archive {
            count += 1
            guard count <= 20_000 else { throw ArchiveInspectionError.invalid("Trop de fichiers dans l’archive.") }
            try Self.validate(path: entry.path)
            guard paths.insert(entry.path.precomposedStringWithCanonicalMapping.lowercased()).inserted else {
                throw ArchiveInspectionError.invalid("Chemins dupliqués dans l’archive.")
            }
            guard entry.type != .symlink else { throw ArchiveInspectionError.invalid("Lien symbolique refusé.") }
            guard entry.uncompressedSize <= 512 * 1024 * 1024 else { throw ArchiveInspectionError.invalid("Fichier trop volumineux.") }
            total += entry.uncompressedSize
            guard total <= 1024 * 1024 * 1024 else { throw ArchiveInspectionError.invalid("Contenu décompressé supérieur à 1 Gio.") }
        }
        var apps: [ArchiveApplication] = []
        var warnings = ["Analyse partielle. Signature, profils, frameworks et extensions restent à vérifier."]
        for entry in archive where entry.type == .file && entry.path.hasSuffix(".app/Info.plist") {
            guard apps.count < 32 else { throw ArchiveInspectionError.invalid("Trop d’applications dans l’archive.") }
            let data = try read(entry, archive: archive, limit: 1024 * 1024)
            guard let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
                  let bundleID = plist["CFBundleIdentifier"] as? String,
                  Self.isBundleIdentifier(bundleID),
                  let executable = plist["CFBundleExecutable"] as? String,
                  !executable.isEmpty, !executable.contains("/"), !executable.contains("\\"), executable != ".", executable != ".." else {
                throw ArchiveInspectionError.invalid("Info.plist invalide ou identifiant/exécutable absent.")
            }
            let appPath = String(entry.path.dropLast("/Info.plist".count))
            guard let binary = archive[appPath + "/" + executable], binary.type == .file else {
                throw ArchiveInspectionError.invalid("Exécutable de l’application absent.")
            }
            let slices = try MachOInspector.inspect(read(binary, archive: archive, limit: 128 * 1024 * 1024))
            let architectures = Set(slices.map(\.architecture)).sorted()
            let declaredPlatforms = plist["CFBundleSupportedPlatforms"] as? [String] ?? []
            let platform = declaredPlatforms.first ?? "Inconnue"
            let binaryPlatforms = Set(slices.flatMap(\.platforms)).sorted()
            let containsWatchDeviceSlice = slices.contains {
                $0.platforms == ["WatchOS"] && ["arm64", "arm64_32"].contains($0.architecture)
            }
            let companionID = plist["WKCompanionAppBundleIdentifier"] as? String
            if !binaryPlatforms.contains(platform) {
                warnings.append("\(bundleID) · la plateforme Mach-O ne confirme pas la plateforme déclarée.")
            } else if platform == "WatchOS" && !containsWatchDeviceSlice {
                warnings.append("\(bundleID) · aucun exécutable pour Apple Watch arm64 ou arm64_32.")
            }
            if let companionID, !Self.isBundleIdentifier(companionID) {
                warnings.append("\(bundleID) · identifiant du compagnon invalide.")
            }
            apps.append(ArchiveApplication(
                name: plist["CFBundleDisplayName"] as? String ?? plist["CFBundleName"] as? String ?? bundleID,
                bundleIdentifier: bundleID, version: plist["CFBundleShortVersionString"] as? String ?? "?",
                minimumOSVersion: plist["MinimumOSVersion"] as? String, platform: platform,
                architectures: architectures, path: appPath, binaryPlatforms: binaryPlatforms,
                companionBundleIdentifier: companionID, containsWatchDeviceSlice: containsWatchDeviceSlice
            ))
        }
        guard !apps.isEmpty else { throw ArchiveInspectionError.invalid("Aucune application compilée .app détectée.") }
        for app in apps where app.isWatchOS {
            guard let ancestor = apps
                .filter({ app.path.hasPrefix($0.path + "/Watch/") })
                .max(by: { $0.path.count < $1.path.count }) else { continue }
            if app.companionBundleIdentifier != ancestor.bundleIdentifier {
                warnings.append("\(app.bundleIdentifier) · relation avec le bundle iPhone à vérifier.")
            }
        }
        if !apps.contains(where: \.isWatchOS) {
            warnings.append("Aucun composant watchOS pour montre physique détecté.")
        }
        return ArchiveReport(apps: apps, warnings: warnings)
    }

    private static func isBundleIdentifier(_ value: String) -> Bool {
        let components = value.split(separator: ".", omittingEmptySubsequences: false)
        return value.utf8.count <= 255 && !components.isEmpty && components.allSatisfy { component in
            !component.isEmpty && component.allSatisfy {
                $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-")
            }
        }
    }

    static func validate(path: String) throws {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        guard !path.isEmpty, !path.hasPrefix("/"), !path.contains("\\"), !path.contains(":"),
              !path.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }),
              !parts.contains(".."), !parts.contains("."), !parts.dropLast().contains("") else {
            throw ArchiveInspectionError.invalid("Chemin dangereux dans l’archive.")
        }
    }

    private func read(_ entry: Entry, archive: Archive, limit: Int) throws -> Data {
        guard entry.uncompressedSize <= limit else { throw ArchiveInspectionError.invalid("Fichier d’analyse trop volumineux.") }
        var data = Data()
        let checksum = try archive.extract(entry) { chunk in
            guard chunk.count <= limit - data.count else { throw ArchiveInspectionError.invalid("Limite de décompression dépassée.") }
            data.append(chunk)
        }
        guard checksum == entry.checksum, data.count == entry.uncompressedSize else {
            throw ArchiveInspectionError.invalid("Intégrité ZIP invalide.")
        }
        return data
    }
}
