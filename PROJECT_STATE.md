# État du projet

Le dépôt de travail est [levyneharfi/WatchDev](https://github.com/levyneharfi/WatchDev). WatchDev 0.1.1 fournit le code de l’app iPhone, du diagnostic WatchConnectivity, de l’inspecteur local et des deux variantes de l’app WatchDev Test. Les trois IPA et leurs sommes sont joints à la [préversion GitHub](https://github.com/levyneharfi/WatchDev/releases/tag/diagnostic-51359145634). La compilation et les preuves de validation sont consignées dans [TEST_RESULTS.md](TEST_RESULTS.md).

Les captures sur l’iPhone de référence confirment l’état d’appairage déclaré par iOS et la reconnaissance de WatchDev Test comme candidat watchOS. Un aller-retour via WatchConnectivity requiert le compagnon du schéma de test installé sur la montre. L’accès à un service de développement pour cette configuration reste à établir. Les fonctions qui dépendent de cet accès sont consignées dans [BLOCKERS.md](BLOCKERS.md).

L’environnement Codex est Linux. Les travaux documentaire, compilation et importateur ont été confiés respectivement à GPT-6 Luna, GPT-6.2 Sol et GPT-6.1 Sol, chacun en réflexion Medium. Le modèle principal a choisi l’architecture, implémenté les cibles Apple et exécuté les validations. Aucune API IA payante externe n’a été utilisée.
