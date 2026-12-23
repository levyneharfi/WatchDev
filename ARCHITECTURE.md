# Architecture

| Composant | Responsabilité |
|---|---|
| `WatchDev/App` et `WatchDev/Features` | Navigation SwiftUI, présentation du diagnostic et import via Fichiers |
| `WatchDev/Services/WatchSessionProbe.swift` | Activation WatchConnectivity, lecture de son état iOS, requête identifiée et expirante vers le compagnon de test |
| `Sources/WatchDevCore` | Interprétation de la disponibilité et validation de la réponse, testables sur Linux |
| `Sources/WatchDevArchive` | Inventaire ZIP/IPA en lecture seule, comparaison des plateformes déclarées et Mach-O, identification du binaire pour montre et cohérence de la relation avec le bundle iPhone |
| `WatchDev/WatchTest` | Compteur watchOS stocké sur la montre et service de réponse dans la cible compagnon |
| `Scripts` | Compilation des cibles, emballage IPA et contrôle de la structure, de la plateforme et de la somme SHA-256 |

Le schéma `WatchDev` produit une app iPhone autonome. Le schéma `WatchDevTestStandalone` produit une app watchOS indépendante. Le schéma `WatchDevTestCompanion` produit une app iPhone qui embarque `WatchDevTestWearable`. La réponse WatchConnectivity retourne les versions observées et un nom de modèle générique fourni par WatchKit. La session dépend du compagnon correspondant réellement installé.

Le rapport d’analyse est enregistré via UserDefaults. Les octets de l’archive sont lus dans le cadre de l’autorisation temporaire accordée par Fichiers. Les contenus sélectionnés pour inspection restent en mémoire puis sont libérés. Le rapport du dernier diagnostic WatchConnectivity vit en mémoire et son partage passe par iOS.

Les cibles iPhone utilisent les deux modules SwiftPM. La cible watchOS dépend uniquement des SDK. ZIPFoundation est épinglé à 0.9.20. Les cibles de production n’utilisent aucun serveur WatchDev, compte ou tunnel.
