# WatchDev

Consulter [PROJECT_STATE.md](PROJECT_STATE.md), [TASKS.md](TASKS.md) et [BLOCKERS.md](BLOCKERS.md) avant toute reprise. Reporter chaque preuve nouvelle dans [TEST_RESULTS.md](TEST_RESULTS.md). Utiliser [DECISIONS.md](DECISIONS.md) et [RESEARCH.md](RESEARCH.md) pour les choix et leurs sources.

- SwiftUI, iOS 17+, watchOS 10+, compilation avec Xcode 26. Les cibles WatchDev Test sont des applications SwiftUI réelles.
- Garder WatchConnectivity dans l’adaptateur dédié. Une association iOS, une réponse du compagnon et une capacité d’installation sont trois observations distinctes.
- Distinguer une tentative, une confirmation par l’utilisateur et une preuve observée via l’appareil.
- Garder hors du dépôt les identifiants Apple, profils privés, certificats personnels, clés et fichiers d’appairage.
- Lancer `swift test` pour les modules portables. Utiliser `Scripts/build-unsigned.sh` sur macOS pour la compilation et la vérification des IPA.
- Publier les informations utilisateur en français. Préserver les dépenses à 0 € et vérifier les limites du fournisseur avant chaque solution de repli.
