# Résultats de validation

| Niveau | Résultat |
|---|---|
| Vérifié dans le code source | WatchConnectivity public, rapport, importateur et cibles WatchDev Test |
| Test automatisé Linux | Swift 6.2.3, `swift test`. 10 tests réussis, 0 échec. États WatchConnectivity, réponse du compagnon, ZIP corrompu, chemins dangereux, liens symboliques, Info.plist et plateformes Mach-O appareil ou simulateur |
| Vérifications statiques | Analyse syntaxique des fichiers Swift Apple, vérification Bash et Actionlint. Le vérificateur Python a accepté les trois structures de test synthétiques et rejeté les variantes signée, simulateur et somme incorrecte |
| Compilation cloud | Xcode 26.6 a compilé et vérifié deux versions de `WatchDev-unsigned.ipa` sur macOS. [Version 0.1.0](https://github.com/levyneharfi/WatchDev/actions/runs/51357241123) · [Version 0.1.1](https://github.com/levyneharfi/WatchDev/actions/runs/51359145634) |
| Compilation WatchDev Test | Xcode 26.6 a compilé et vérifié les deux archives appareil. [Autonome](https://github.com/levyneharfi/WatchDev/actions/runs/51357722921) · [Compagnon](https://github.com/levyneharfi/WatchDev/actions/runs/51357731417) |
| Contrôle des fichiers publiés | Les trois IPA ont été téléchargés depuis la préversion. Le vérificateur de structure et `sha256sum -c` ont réussi pour les trois. L’inspecteur Swift a reconnu un bundle iPhone dans le diagnostic, un bundle watchOS dans l’autonome et les deux bundles dans le compagnon |
| Simulateur iPhone | Le journal confirme le lancement de WatchDev 0.1.1 et un processus encore actif après 5 secondes. L’exécution a ensuite été annulée alors que son statut global affichait encore « en cours ». [Journal du lancement](https://github.com/levyneharfi/WatchDev/actions/runs/51359205104/job/158674719191) |
| iPhone physique | Les captures montrent WatchDev à l’écran, « Appairage iPhone · Oui » et un rapport d’importation qui reconnaît WatchDev Test comme candidat watchOS |
| Apple Watch physique | L’iPhone signale une montre appairée dans une session WatchConnectivity active. La joignabilité du compagnon et la version watchOS observée sont indisponibles. L’échange avec la montre, le transfert et l’installation restent à valider |
| Hypothèse ouverte | Installation autorisée du compagnon sur la montre de référence depuis l’iPhone seul, avec un compte gratuit |
| Fonctionnalité bloquée | Voir [BLOCKERS.md](BLOCKERS.md) |

## Sommes SHA-256 contrôlées

| Fichier | SHA-256 |
|---|---|
| `WatchDev-unsigned.ipa` | `c3205dc62fe05982b245657dec6acab9cd2d838854210873b6573aa5e09fdff5` |
| `WatchDevTestStandalone-unsigned.ipa` | `1b4ea21f746dc412e3197bc88ca3fbfca87036da0f7cb4875c117a051347ea6c` |
| `WatchDevTestCompanion-unsigned.ipa` | `61dd07515ce27f57540410481c0f077c9f5d760de5519461af8782d3213cf995` |

Les artefacts et leurs fichiers SHA-256 sont publiés dans la [préversion GitHub](https://github.com/levyneharfi/WatchDev/releases/tag/diagnostic-51359145634). [Exécution de publication](https://github.com/levyneharfi/WatchDev/actions/runs/51360086059)

Le compte GitHub Actions a créé la première préversion. La création directe de la deuxième a renvoyé un 403. La publication a réussi après création d’un brouillon sur le tag du build, puis envoi et vérification des fichiers par le workflow. Les deux bundles iPhone de cette préversion incluent l’avis MIT de ZIPFoundation.
