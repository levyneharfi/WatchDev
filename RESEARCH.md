# WatchDev — notes de faisabilité et sources publiques

État documentaire consulté le 2026-12-23. Ce relevé compare des affirmations publiques à des docs Apple; il ne constitue pas une validation indépendante de builds ni de procédures d’installation.

## Ce que les docs Apple établissent

- **WatchConnectivity** est un framework de communication entre une app iOS et son app watchOS associée. Apple décrit les transferts via `WCSession` (messages interactifs, contexte d’application, fichiers et données utilisateur) et les règles de disponibilité/réception. Il sert à synchroniser/communiquer entre apps déjà installées; la documentation ne le présente pas comme un transport d’installation d’apps ni comme une API de provisionnement. [Apple: Watch Connectivity](https://developer.apple.com/documentation/watchconnectivity) · [WCSession](https://developer.apple.com/documentation/watchconnectivity/wcsession)
- **Developer Mode** est un réglage de sécurité requis pour certaines activités de développement, notamment l’exécution d’apps installées par Xcode et certains outils de développement. Activer ce mode ne confère pas d’identité de signature, de profil de provisionnement, d’autorisation de distribution ou d’API d’installation à une app iOS. Le guide Apple disponible porte sur l’appareil; il ne démontre pas à lui seul un parcours de déploiement d’app watchOS depuis une app tierce. [Apple: Enabling Developer Mode on a device](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
- **Personal Team / compte Apple gratuit** : Xcode permet à un compte Apple de signer et d’exécuter des apps de développement sur ses propres appareils via l’équipe personnelle, avec des limitations. Cela n’équivaut pas à l’adhésion Apple Developer Program ni à une capacité générale de distribution. Les sources Apple publiques consultées n’affirment pas qu’un compte gratuit fournisse à une app tierce les droits d’enregistrer/provisionner une Apple Watch ou d’installer son bundle compagnon par WatchConnectivity. [Apple: Choosing a membership](https://developer.apple.com/support/compare-memberships/) · [Apple: Run your app on simulated or physical devices](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices)
- **Parcours pris en charge** : la documentation Apple documente Xcode, le provisioning/signing Apple et la distribution via les canaux Apple. Pour une app watchOS, la montre est une cible associée à l’iPhone dans l’outillage de développement; les sources ci-dessus ne suffisent pas à établir un mécanisme public d’installation autonome contrôlé par une app iPhone. À concevoir comme une limite de faisabilité tant qu’une doc Apple explicite n’est pas trouvée.

## Croisement des dépôts publics

| Projet | Faits déclarés dans README / métadonnées publiques | Portée pour WatchDev |
|---|---|---|
| [FrizzleM/SideInstaller](https://github.com/FrizzleM/SideInstaller) | Projet iOS visant l’installation directe de SideStore et LiveContainer; README revendique un parcours sans PC et cite pairing, provisioning et installation. | Montre une approche communautaire centrée iOS, mais pas de preuve Apple de prise en charge watchOS. README contient des avertissements de provenance/identifiants; ne pas en déduire une garantie de sécurité. |
| [SideStore/SideStore](https://github.com/SideStore/SideStore) | Fork communautaire d’AltStore; indique signer des apps avec certificat de développement personnel et permettre le sideloading iOS. | Référence de signature/refresh iOS; le README consulté ne prouve pas l’installation d’un compagnon watchOS. |
| [9andmoai/Fairway](https://github.com/9andmoai/Fairway) | Le README décrit une app iPhone + Apple Watch, une variante SideStore modifiée pour Watch et des tests réels limités (compte gratuit, Windows, iPhone 16e, Watch Series 7); il distingue les éléments non encore testés. | Preuve publique la plus directe qu’un prototype communautaire affirme un résultat concret, mais fortement borné à sa configuration et à ses composants modifiés. Ce n’est ni un support Apple ni une preuve de généralité. |
| [StikDebug/StikDebug](https://github.com/StikDebug/StikDebug) | Décrit un debugger/JIT en local iOS 17.4+ s’appuyant sur `idevice`. | Contexte de communication/outillage iOS; ne documente pas une API watchOS publique ni un pipeline de déploiement pris en charge. |
| [jkcoxson/idevice](https://github.com/jkcoxson/idevice) | Bibliothèque Rust pour services iOS, inspirée de libimobiledevice/pymobiledevice3; README qualifie le projet d’en recherche/développement avec API non stabilisée. | Indique l’existence de protocoles/outils communautaires côté appareil iOS; ne prouve ni disponibilité sur watchOS ni compatibilité stable/soutenue pour l’installation d’apps Watch. |
| [doronz88/pymobiledevice3](https://github.com/doronz88/pymobiledevice3) | Implémentation Python de protocoles/services iDevice. | Outillage de communication appareil utile comme contexte, sans preuve de support Apple ou d’un chemin de déploiement watchOS d’app tierce. |
| [Rzbck/iloader-watch-companion](https://github.com/Rzbck/iloader-watch-companion) | Projet explicitement expérimental et indépendant; README affirme validation physique d’un chemin Windows iPhone + Watch et énumère la réécriture des relations de bundles, provisioning et signature explicite du compagnon. Il précise que cela n’implique pas une compatibilité universelle. | Démonstration communautaire à examiner pour architecture/faisabilité. Son propre cadrage déconseille d’extrapoler à d’autres versions, appareils, entitlements ou configurations. |
| [FrizzleM/siboot](https://github.com/FrizzleM/siboot) | Petit client terminal lié à SideInstaller; le README indique l’usage d’un compte Apple et avertit de ne l’utiliser que depuis les sources officielles du projet. | Ne change pas les capacités documentées par Apple; provenance et traitement d’identifiants sont des points de revue. |
| [altstoreio/AltStore](https://github.com/altstoreio/AltStore) | App iOS alternative qui signe des apps avec certificat de développement personnel; README explique le rôle d’AltServer et le refresh. | Ancrage public pour l’écosystème sideloading iOS; n’établit pas à lui seul un déploiement de compagnon Watch. |
| [AltSign](https://github.com/altstoreio/AltSign) | L’URL `altstoreio/AltSign` renvoie 404 dans l’API GitHub lors de cette consultation; aucun dépôt public n’a pu être confirmé sous ce chemin exact. | Ne pas s’appuyer sur ce nom/chemin sans retrouver l’emplacement actuel (le dépôt peut avoir été déplacé/renommé). |
| [libimobiledevice](https://github.com/libimobiledevice/libimobiledevice) | Bibliothèque multiplateforme qui implémente des protocoles natifs pour communiquer avec des appareils iOS; le README précise qu’elle ne requiert pas le jailbreak. | Bon contexte sur l’outillage tiers de protocoles iOS, sans engagement Apple et sans preuve de support direct de watchOS comme cible installable. |

## Conclusion de conception

Séparer trois capacités dans les hypothèses du produit : (1) communication d’apps déjà appariées via WatchConnectivity; (2) développement/installations via Xcode et signing/provisioning Apple; (3) installation depuis un outil iOS tiers. Les deux premières ont une documentation Apple pertinente. Les dépôts communautaires suggèrent des expérimentations du troisième type, mais avec un périmètre et une compatibilité à valider projet par projet. Ne pas présenter Developer Mode ni WatchConnectivity comme autorisant, à eux seuls, l’installation d’un compagnon watchOS.

## Références de dépôts

- SideInstaller: https://github.com/FrizzleM/SideInstaller
- SideStore: https://github.com/SideStore/SideStore
- Fairway: https://github.com/9andmoai/Fairway
- StikDebug: https://github.com/StikDebug/StikDebug
- idevice: https://github.com/jkcoxson/idevice
- pymobiledevice3: https://github.com/doronz88/pymobiledevice3
- iLoader Watch companion: https://github.com/Rzbck/iloader-watch-companion
- siboot: https://github.com/FrizzleM/siboot
- AltStore: https://github.com/altstoreio/AltStore
- AltSign path checked: https://github.com/altstoreio/AltSign
- libimobiledevice: https://github.com/libimobiledevice/libimobiledevice
