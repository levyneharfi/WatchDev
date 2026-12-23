import SwiftUI
import WatchDevCore

struct DashboardView: View {
    let probe: WatchSessionProbe
    let importAction: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                WatchOverview(probe: probe)
                PrimaryAction(title: "Importer une application", icon: "square.and.arrow.down", action: importAction)
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("WatchDev")
    }
}

private struct WatchOverview: View {
    let probe: WatchSessionProbe

    var body: some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: 28))
        } else {
            content.background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 15) {
            Image(systemName: "applewatch")
                .font(.largeTitle.weight(.medium))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text(probe.reply?.model ?? "Apple Watch")
                .font(.title2.bold())
            LabeledContent("Appairage iPhone", value: probe.status.paired.rawValue)
            LabeledContent("watchOS observé", value: probe.reply?.watchOSVersion ?? "Indisponible")
            LabeledContent("Compagnon joignable", value: probe.status.reachable.rawValue)
            LabeledContent("Mode développeur", value: "À vérifier sur la montre")
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WatchDetailsView: View {
    let probe: WatchSessionProbe

    var body: some View {
        List {
            Section("Montre active") {
                LabeledContent("Appairage iPhone", value: probe.status.paired.rawValue)
                LabeledContent("Modèle déclaré", value: probe.reply?.model ?? "Indisponible")
                LabeledContent("watchOS", value: probe.reply?.watchOSVersion ?? "Indisponible")
                LabeledContent("Compagnon joignable", value: probe.status.reachable.rawValue)
                Button("Actualiser", systemImage: "arrow.clockwise", action: probe.refresh)
            }
            Section("Mode développeur") {
                Text("Sur la montre, ouvrez Réglages, puis Confidentialité et sécurité. Si Mode développeur apparaît, l’écran de la montre vous guide pour l’activer.")
                Link("Consulter la procédure Apple", destination: AppleDocumentation.developerMode)
            }
        }
        .navigationTitle("Apple Watch")
    }
}

struct DiagnosticsView: View {
    let probe: WatchSessionProbe

    var body: some View {
        List {
            Section("WatchConnectivity") {
                LabeledContent("Session", value: probe.status.session.rawValue)
                LabeledContent("Appairage iPhone", value: probe.status.paired.rawValue)
                if let checkedAt = probe.checkedAt {
                    LabeledContent("Dernière mesure", value: checkedAt.formatted(date: .omitted, time: .standard))
                }
                if probe.status.session == .activating { ProgressView("Ouverture de la session") }
                if let error = probe.error { Label(error, systemImage: "exclamationmark.triangle") }
                Button("Réessayer", systemImage: "arrow.clockwise", action: probe.refresh)
            }

            #if WATCHDEV_HAS_COMPANION
            Section("Aller-retour de test") {
                LabeledContent("Compagnon installé", value: probe.status.companionInstalled.rawValue)
                LabeledContent("Compagnon joignable", value: probe.status.reachable.rawValue)
                Button("Envoyer un test", systemImage: "dot.radiowaves.left.and.right", action: probe.ping)
                    .disabled(probe.status.reachable != .yes || probe.isPinging)
                if probe.isPinging { ProgressView("Attente de la réponse") }
                if let reply = probe.reply, let replyAt = probe.replyAt {
                    Label("Réponse reçue à \(replyAt.formatted(date: .omitted, time: .standard))", systemImage: "checkmark.circle")
                    LabeledContent("watchOS", value: reply.watchOSVersion)
                    LabeledContent("Version du compagnon", value: reply.appVersion)
                } else {
                    Text("Ouvrez WatchDev Test sur votre montre pour effectuer la mesure.")
                        .foregroundStyle(.secondary)
                }
            }
            #endif

            Section("Rapport") {
                NavigationLink("Voir les détails") {
                    ScrollView {
                        Text(report).font(.body.monospaced())
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .textSelection(.enabled)
                    }
                    .navigationTitle("Rapport de diagnostic")
                }
                ShareLink(item: report) {
                    Label("Partager le rapport", systemImage: "square.and.arrow.up")
                }
            }
        }
        .navigationTitle("Diagnostics")
    }

    private var report: String {
        var lines = [
            "WatchDev \(AppleDocumentation.appVersion)",
            "Mesure UTC · \(probe.checkedAt?.ISO8601Format() ?? "En attente")",
            "WatchConnectivity · \(probe.status.session.rawValue)",
            "Appairage déclaré par iOS · \(probe.status.paired.rawValue)",
            "Mode développeur · vérification manuelle"
        ]
        #if WATCHDEV_HAS_COMPANION
        lines.append("Compagnon WatchDev · \(probe.status.companionInstalled.rawValue)")
        lines.append("Compagnon joignable · \(probe.status.reachable.rawValue)")
        #endif
        if let reply = probe.reply {
            lines.append("Réponse du compagnon · \(reply.model), watchOS \(reply.watchOSVersion)")
        }
        if let error = probe.error { lines.append(error) }
        return lines.joined(separator: "\n")
    }
}

enum AppleDocumentation {
    static let developerMode = URL(string: "https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device")!
    static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }
}

struct SettingsView: View {
    var body: some View {
        List {
            Section("WatchDev") {
                LabeledContent("Version", value: AppleDocumentation.appVersion)
                Text("L’analyse des fichiers et le diagnostic s’exécutent sur cet iPhone. Vous choisissez si vous partagez un rapport.")
            }
            Section("Documentation") {
                Link("Mode développeur Apple", destination: AppleDocumentation.developerMode)
                Link("Dépôt WatchDev", destination: URL(string: "https://github.com/levyneharfi/WatchDev")!)
            }
        }
        .navigationTitle("Réglages")
    }
}
