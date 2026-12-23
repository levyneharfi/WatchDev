# Résultats de validation

| Niveau | Résultat |
|---|---|
| Vérifié dans le code source | WatchConnectivity public, rapport, importateur et cibles WatchDev Test |
| Test automatisé Linux | Swift 6.2.3, `swift test`. 10 tests réussis, 0 échec. États WatchConnectivity, réponse du compagnon, ZIP corrompu, chemins dangereux, liens symboliques, Info.plist et architectures |
| Vérifications statiques | Analyse syntaxique des fichiers Swift Apple, vérification Bash et Actionlint. Le vérificateur Python a accepté les trois structures de test synthétiques et rejeté les variantes signée, simulateur et somme incorrecte |
| Compilation cloud | Xcode 26.6 a compilé et vérifié `WatchDev-unsigned.ipa` sur macOS. [Exécution et journal](https://github.com/levyneharfi/WatchDev/actions/runs/51357241123) |
| Compilation WatchDev Test | Xcode 26.6 a compilé et vérifié les deux archives appareil. [Autonome](https://github.com/levyneharfi/WatchDev/actions/runs/51357722921) · [Compagnon](https://github.com/levyneharfi/WatchDev/actions/runs/51357731417) |
| Contrôle des fichiers publiés | Les trois IPA ont été téléchargés depuis la préversion. Le vérificateur de structure et `sha256sum -c` ont réussi pour les trois. L’inspecteur Swift a reconnu un bundle iPhone dans le diagnostic, un bundle watchOS dans l’autonome et les deux bundles dans le compagnon |
| Simulateur | En attente |
| iPhone physique | En attente |
| Apple Watch physique | En attente |
| Hypothèse ouverte | Visibilité d’une montre appairée via WatchConnectivity sur l’iPhone de référence pour une app iPhone autonome |
| Fonctionnalité bloquée | Voir [BLOCKERS.md](BLOCKERS.md) |

## Sommes SHA-256 contrôlées

| Fichier | SHA-256 |
|---|---|
| `WatchDev-unsigned.ipa` | `3406c8f2bfa121671ed32f5096a1cc75a598e9762ffbe06c781171e869accf15` |
| `WatchDevTestStandalone-unsigned.ipa` | `1b4ea21f746dc412e3197bc88ca3fbfca87036da0f7cb4875c117a051347ea6c` |
| `WatchDevTestCompanion-unsigned.ipa` | `05af711fcb935ffa33809ac7b6796e7090f143523be9cd4fb37a399a1259c113` |

Les artefacts et leurs fichiers SHA-256 sont publiés dans la [préversion GitHub](https://github.com/levyneharfi/WatchDev/releases/tag/diagnostic-51357241123). [Exécution de publication](https://github.com/levyneharfi/WatchDev/actions/runs/51358186163)
