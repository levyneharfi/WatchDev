# WatchDev

WatchDev est un diagnostic iPhone pour Apple Watch et un inspecteur local d’archives d’applications. La montre de référence est une Apple Watch Ultra de première génération sous watchOS 26.6. Sa validation physique reste à effectuer.

| Fonction | Périmètre du jalon |
|---|---|
| Apple Watch | État d’appairage déclaré à WatchConnectivity et rapport exportable |
| Analyse locale | Sélection d’IPA ou de ZIP dans Fichiers, inventaire .app et métadonnées, rapport du dernier fichier analysé |
| WatchDev Test | Compteur SwiftUI persistant, variant autonome et variant compagnon avec aller-retour WatchConnectivity |
| Mode développeur | Vérification guidée dans les réglages de la montre |
| Déploiement d’apps watchOS | En attente d’un parcours autorisé, vérifié et compatible avec un compte gratuit |

## Depuis l’iPhone

Téléchargez [WatchDev-unsigned.ipa](https://github.com/levyneharfi/WatchDev/releases/download/diagnostic-51359145634/WatchDev-unsigned.ipa) et suivez le [guide d’installation et de test](Documentation/UTILISATION.md). Les deux variantes WatchDev Test et les sommes SHA-256 sont jointes à la [préversion GitHub](https://github.com/levyneharfi/WatchDev/releases/tag/diagnostic-51359145634).

## Compilation et preuves

`swift test` exécute les tests portables. Sous macOS avec Xcode 26, `Scripts/build-unsigned.sh all` produit et vérifie les trois archives et leurs sommes SHA-256 dans `artifacts/`. Le workflow GitHub compile le diagnostic lors des changements de code sur la branche principale d’un dépôt public. L’entrée manuelle `variant` permet de choisir les cibles de test. Codemagic fournit un workflow manuel de repli.

- [Architecture](ARCHITECTURE.md) et [décisions](DECISIONS.md)
- [Audit de faisabilité](RESEARCH.md) et [compatibilité](Documentation/COMPATIBILITE.md)
- [Sécurité et confidentialité](Documentation/SECURITE.md)
- [Résultats de tests](TEST_RESULTS.md) et [blocages](BLOCKERS.md)
