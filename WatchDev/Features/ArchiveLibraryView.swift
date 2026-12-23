import Foundation
import Observation
import SwiftUI
import UniformTypeIdentifiers
import WatchDevArchive

@MainActor
@Observable
final class ArchiveLibrary {
    private(set) var report: ArchiveReport?
    private(set) var error: String?
    private(set) var isAnalyzing = false
    private let defaults: UserDefaults
    private let storageKey = "archiveReportV1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey) {
            report = try? JSONDecoder().decode(ArchiveReport.self, from: data)
        }
    }

    func handleImport(_ result: Result<URL, Error>) {
        guard !isAnalyzing else { return }
        switch result {
        case .success(let url):
            isAnalyzing = true
            error = nil
            let analysis = Task.detached(priority: .userInitiated) {
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                return try ArchiveInspector().inspect(url: url)
            }
            Task {
                defer { isAnalyzing = false }
                do {
                    let result = try await analysis.value
                    defaults.set(try JSONEncoder().encode(result), forKey: storageKey)
                    report = result
                } catch {
                    self.error = error.localizedDescription
                }
            }
        case .failure(let failure):
            error = failure.localizedDescription
        }
    }

    func clear() {
        defaults.removeObject(forKey: storageKey)
        report = nil
        error = nil
    }
}

struct ArchiveLibraryView: View {
    let library: ArchiveLibrary
    @Binding var importRequested: Bool

    var body: some View {
        List {
            Section {
                Button("Importer depuis Fichiers", systemImage: "square.and.arrow.down") {
                    importRequested = true
                }
                .disabled(library.isAnalyzing)
                if library.isAnalyzing { ProgressView("Analyse de l’archive") }
                if let error = library.error {
                    Label(error, systemImage: "exclamationmark.triangle")
                }
            } footer: {
                Text("Les archives IPA et ZIP sont analysées localement. Un résultat favorable confirme la présence d’un candidat watchOS à examiner.")
            }

            if let report = library.report {
                Section("Dernière analyse conservée") {
                    if !report.apps.contains(where: \.isWatchOS) {
                        Label("Aucune application watchOS reconnue", systemImage: "applewatch.slash")
                    }
                    ForEach(report.apps.indices, id: \.self) { index in
                        let app = report.apps[index]
                        NavigationLink {
                            List {
                                LabeledContent("Identifiant", value: app.bundleIdentifier)
                                LabeledContent("Version", value: app.version)
                                LabeledContent("Plateforme déclarée", value: app.platform)
                                LabeledContent("Plateforme Mach-O", value: app.binaryPlatforms?.joined(separator: ", ") ?? "Inconnue")
                                if let companion = app.companionBundleIdentifier {
                                    LabeledContent("Identifiant du compagnon", value: companion)
                                }
                                LabeledContent("Architectures", value: app.architectures.joined(separator: ", "))
                                LabeledContent("Système minimal", value: app.minimumOSVersion ?? "Inconnu")
                                LabeledContent("Chemin", value: app.path)
                            }
                            .navigationTitle(app.name)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(app.name)
                                Text(app.platform).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    ForEach(report.warnings.indices, id: \.self) { index in
                        Label(report.warnings[index], systemImage: "exclamationmark.triangle")
                    }
                    Button("Effacer le rapport", role: .destructive, action: library.clear)
                        .disabled(library.isAnalyzing)
                }
            }
        }
        .fileImporter(
            isPresented: $importRequested,
            allowedContentTypes: [.zip, UTType(filenameExtension: "ipa") ?? .item],
            onCompletion: library.handleImport
        )
        .navigationTitle("Applications")
    }
}
