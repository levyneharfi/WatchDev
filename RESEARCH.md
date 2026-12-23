# WatchDev — notes de faisabilité et sources publiques

État documentaire consulté le 2026-12-23. Ce relevé compare des affirmations publiques à des docs Apple; il ne constitue pas une validation indépendante de builds ni de procédures d’installation.

## Ce que les docs Apple établissent

- **WatchConnectivity** est un framework de communication entre une app iOS et son app watchOS associée. Apple décrit les transferts via `WCSession` (messages interactifs, contexte d’application, fichiers et données utilisateur) et les règles de disponibilité/réception. Il sert à synchroniser/communiquer entre apps déjà installées; la documentation ne le présente pas comme un transport d’installation d’apps ni comme une API de provisionnement. [Apple: Watch Connectivity](https://developer.apple.com/documentation/watchconnectivity) · [WCSession](https://developer.apple.com/documentation/watchconnectivity/wcsession)
- **Developer Mode** est un réglage de sécurité requis pour certaines activités de développement, notamment l’exécution d’apps installées par Xcode et certains outils de développement. Activer ce mode ne confère pas d’identité de signature, de profil de provisionnement, d’autorisation de distribution ou d’API d’installation à une app iOS. Le guide Apple disponible porte sur l’appareil; il ne démontre pas à lui seul un parcours de déploiement d’app watchOS depuis une app tierce. [Apple: Enabling Developer Mode on a device](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
- **Personal Team / compte Apple gratuit** : Xcode permet à un compte Apple de signer et d’exécuter des apps de développement sur ses propres appareils via l’équipe personnelle, avec des limitations. Cela n’équivaut pas à l’adhésion Apple Developer Program ni à une capacité générale de distribution. Les sources Apple publiques consultées n’affirment pas qu’un compte gratuit fournisse à une app tierce les droits d’enregistrer/provisionner une Apple Watch ou d’installer son bundle compagnon par WatchConnectivity. [Apple: Choosing a membership](https://developer.apple.com/support/compare-memberships/) · [Apple: Run your app on simulated or physical devices](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices)
- **Parcours pris en charge** : la documentation Apple documente Xcode, le provisioning/signing Apple et la distribution via les canaux Apple. Pour une app watchOS, la montre est une cible associée à l’iPhone dans l’outillage de développement; les sources ci-dessus ne suffisent pas à établir un mécanisme public d’installation autonome contrôlé par une app iPhone. À concevoir comme une limite de faisabilité tant qu’une doc Apple explicite n’est pas trouvée.

Le guide Apple précise que le réglage apparaît si l’appairage de développement est lancé ou si l’appareil a déjà été appairé à un Mac. La section consacrée à watchOS prévoit une confirmation sur la montre après son redémarrage. Cette procédure documente le parcours Device Hub et l’action manuelle de l’utilisateur. [Note Apple sur l’affichage du réglage](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)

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

## Révisions, versions et licences consultées

Les champs proviennent des points de terminaison publics de GitHub. La release publiée et le tag renvoyé en tête sont indiqués séparément. La date de push est un signal d’activité.

| Projet | Release publiée | Tag en tête | Dernier push UTC | Licence déclarée | Source figée |
|---|---|---|---|---|---|
| FrizzleM/SideInstaller | v2.6.0 | v2.6.0 | 2026-12-22 | [NOASSERTION](https://github.com/FrizzleM/SideInstaller/blob/a72338653c768b1c5bef9a6a299cf70790650b31/LICENSE.md) | [README @ a72338653](https://github.com/FrizzleM/SideInstaller/blob/a72338653c768b1c5bef9a6a299cf70790650b31/README.md) |
| SideStore/SideStore | 0.7.0-alpha | v1.6.3 | 2026-12-16 | [AGPL-3.0](https://github.com/SideStore/SideStore/blob/452e5f97796e8feae1725e7b15f4b1b0923c8a08/LICENSE) | [README @ 452e5f977](https://github.com/SideStore/SideStore/blob/452e5f97796e8feae1725e7b15f4b1b0923c8a08/README.md) |
| 9andmoai/Fairway | fairway-v0.5.3 | watch-refresh-verified-20261105 | 2026-12-16 | [AGPL-3.0](https://github.com/9andmoai/Fairway/blob/ae14c024fb68cda13e38422faa9caabdb1413aab/LICENSE) | [README @ ae14c024f](https://github.com/9andmoai/Fairway/blob/ae14c024fb68cda13e38422faa9caabdb1413aab/README.md) |
| StikDebug/StikDebug | 3.4.0 | 3.4.0 | 2026-12-16 | [AGPL-3.0](https://github.com/StikDebug/StikDebug/blob/a70698fb4d720c8dfcbe98b444e28ebfb8fe2b36/LICENSE) | [README @ a70698fb4](https://github.com/StikDebug/StikDebug/blob/a70698fb4d720c8dfcbe98b444e28ebfb8fe2b36/README.md) |
| jkcoxson/idevice | v0.1.68 | v0.1.68 | 2026-12-02 | [MIT](https://github.com/jkcoxson/idevice/blob/49e95846aede47a819177fcd51fcfbf92f1087a1/LICENSE.txt) | [README @ 49e95846a](https://github.com/jkcoxson/idevice/blob/49e95846aede47a819177fcd51fcfbf92f1087a1/README.md) |
| doronz88/pymobiledevice3 | v11.83.0 | v11.83.0 | 2026-12-23 | [GPL-3.0](https://github.com/doronz88/pymobiledevice3/blob/38ae76cb84f9f1fadec6e24772418416ebe5f015/LICENSE) | [README @ 38ae76cb8](https://github.com/doronz88/pymobiledevice3/blob/38ae76cb84f9f1fadec6e24772418416ebe5f015/README.md) |
| Rzbck/iloader-watch-companion | — | — | 2026-09-10 | [MIT](https://github.com/Rzbck/iloader-watch-companion/blob/404fe4c7f8ad610552ec2a4bc79a0d8d86c3048c/LICENSE) | [README @ 404fe4c7f](https://github.com/Rzbck/iloader-watch-companion/blob/404fe4c7f8ad610552ec2a4bc79a0d8d86c3048c/README.md) |
| FrizzleM/siboot | — | — | 2026-12-16 | À confirmer | [README @ 8ca90ee78](https://github.com/FrizzleM/siboot/blob/8ca90ee78e04ef40c2e4909c84e878edb42265e6/README.md) |
| altstoreio/AltStore | v2.3 | v2.3 | 2026-11-25 | [AGPL-3.0](https://github.com/altstoreio/AltStore/blob/56854e66fef2eac32dad88dcbad1dc131d430e60/LICENSE) | [README @ 56854e66f](https://github.com/altstoreio/AltStore/blob/56854e66fef2eac32dad88dcbad1dc131d430e60/README.md) |
| altstoreio/AltSign | — | — | — | — | [404 lors de la consultation](https://api.github.com/repos/altstoreio/AltSign) |
| libimobiledevice/libimobiledevice | 1.4.0 | 1.4.0 | 2026-12-20 | [LGPL-2.1](https://github.com/libimobiledevice/libimobiledevice/blob/d575e482df84eab43d84cbd8670e63892992bd20/COPYING) | [README @ d575e482d](https://github.com/libimobiledevice/libimobiledevice/blob/d575e482df84eab43d84cbd8670e63892992bd20/README.md) |

### Manifestes et pages de compatibilité au même commit

- SideStore/SideStore. [.gitmodules](https://github.com/SideStore/SideStore/blob/452e5f97796e8feae1725e7b15f4b1b0923c8a08/.gitmodules) · [Package.resolved](https://github.com/SideStore/SideStore/blob/452e5f97796e8feae1725e7b15f4b1b0923c8a08/AltStore.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved)
- 9andmoai/Fairway. [SIDESTORE_WATCH_FEASIBILITY.md](https://github.com/9andmoai/Fairway/blob/ae14c024fb68cda13e38422faa9caabdb1413aab/docs/old/SIDESTORE_WATCH_FEASIBILITY.md) · [WATCH_PERSONAL_RESULTS.md](https://github.com/9andmoai/Fairway/blob/ae14c024fb68cda13e38422faa9caabdb1413aab/docs/old/WATCH_PERSONAL_RESULTS.md)
- StikDebug/StikDebug. [Package.resolved](https://github.com/StikDebug/StikDebug/blob/a70698fb4d720c8dfcbe98b444e28ebfb8fe2b36/StikDebug.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved)
- jkcoxson/idevice. [Cargo.toml](https://github.com/jkcoxson/idevice/blob/49e95846aede47a819177fcd51fcfbf92f1087a1/Cargo.toml)
- doronz88/pymobiledevice3. [pyproject.toml](https://github.com/doronz88/pymobiledevice3/blob/38ae76cb84f9f1fadec6e24772418416ebe5f015/pyproject.toml)
- Rzbck/iloader-watch-companion. [COMPATIBILITY.md](https://github.com/Rzbck/iloader-watch-companion/blob/404fe4c7f8ad610552ec2a4bc79a0d8d86c3048c/docs/COMPATIBILITY.md) · [TESTING.md](https://github.com/Rzbck/iloader-watch-companion/blob/404fe4c7f8ad610552ec2a4bc79a0d8d86c3048c/docs/TESTING.md)
- FrizzleM/siboot. [.gitmodules](https://github.com/FrizzleM/siboot/blob/8ca90ee78e04ef40c2e4909c84e878edb42265e6/.gitmodules)
- altstoreio/AltStore. [.gitmodules](https://github.com/altstoreio/AltStore/blob/56854e66fef2eac32dad88dcbad1dc131d430e60/.gitmodules) · [Package.resolved](https://github.com/altstoreio/AltStore/blob/56854e66fef2eac32dad88dcbad1dc131d430e60/AltStore.xcworkspace/xcshareddata/swiftpm/Package.resolved)
- libimobiledevice/libimobiledevice. [configure.ac](https://github.com/libimobiledevice/libimobiledevice/blob/d575e482df84eab43d84cbd8670e63892992bd20/configure.ac)

Les dépôts étudiés servent à la comparaison documentaire. Les sources retenues pour les cibles de ce jalon sont les SDK Apple et ZIPFoundation. Les données de compatibilité communautaires restent des déclarations des mainteneurs dans leur environnement.

### Emplacement d’AltSign

Le fichier `.gitmodules` d’AltStore référence `rileytestut/AltSign`. Le dépôt est accessible, non archivé et son dernier push observé date du 9 décembre 2026. La dernière version publiée et la licence GitHub n’ont pas été confirmées à cette adresse. WatchDev n’incorpore pas ce code. [Déclaration d’AltStore](https://github.com/altstoreio/AltStore/blob/56854e66fef2eac32dad88dcbad1dc131d430e60/.gitmodules) · [Dépôt AltSign au commit observé](https://github.com/rileytestut/AltSign/tree/1c44cfdcafc1ef301c9a0a20a96be0983bb5a003)

### Suivi public des variantes watchOS

- Le signalement SideStore décrit un défaut de cohérence entre l’identifiant du bundle Watch et celui du compagnon iPhone. Cela motive la vérification des relations de bundle dans l’inspecteur. [SideStore #1830](https://github.com/SideStore/SideStore/issues/1830)
- AltStore Classic suit une proposition ouverte pour l’installation Apple Watch. Cette proposition reste une demande de prise en charge. [AltStore #1912](https://github.com/altstoreio/AltStore/issues/1912)
- Fairway publie ses essais de la variante communautaire de SideStore pour Watch. Le scénario physique déclaré utilise Windows, un iPhone 16e, une Series 7 et un compte Apple gratuit. [README Fairway au commit étudié](https://github.com/9andmoai/Fairway/blob/ae14c024fb68cda13e38422faa9caabdb1413aab/README.md)


### Préparation du Mode développeur sans Xcode

- WatchBridge v0.1.9 documente la préparation du réglage sur la montre et exige un branchement USB de l’iPhone au poste qui exécute WatchBridge pour cette étape. L’activation et la confirmation se font sur la montre. Le système peut ensuite utiliser le Wi-Fi pour les installations et renouvellements. Les données publiées ne valident pas le cas de l’Ultra 1 sous watchOS 26.6. [Version 0.1.9](https://github.com/AdminZachary/WatchBridge/releases/tag/v0.1.9) · [Prérequis de WatchBridge](https://github.com/AdminZachary/WatchBridge#readme)
- Le parcours Fairway pour la variante SideStore avec support Watch a utilisé un PC Windows et une connexion USB pour le premier relevé de la montre. Son option « Prepare Watch pairing » demande une confirmation sur la montre. Les documents consultés ne confirment pas que cette option fasse apparaître à elle seule le réglage Mode développeur sur une montre où il est absent. [Guide Fairway](https://github.com/9andmoai/Fairway#readme)
- Sur les appareils de référence, le test Tailscale entre le Mac distant et l’iPhone a réussi. Le même essai a laissé l’iPhone au statut `unavailable` dans Xcode. Apple documente l’utilisation du même réseau Wi-Fi pour la découverte sans fil dans Device Hub. [Device Hub](https://developer.apple.com/documentation/xcode/managing-your-simulated-and-physical-devices-in-device-hub)
