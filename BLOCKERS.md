# Blocages et validations restant à réaliser

- L’iPhone de référence signale une montre appairée. Le test d’aller-retour nécessite le compagnon WatchDev Test installé sur la montre via un parcours autorisé.
- WatchConnectivity expose l’appairage et des échanges avec l’app associée. La documentation publique étudiée ne fournit pas d’API pour l’UDID, les services de développement de la montre ou la commande d’affichage de Mode développeur depuis ce type d’app iPhone.
- Les essais communautaires repérés portent sur des appareils, versions ou outils différents. Aucune validation indépendante ne couvre l’Ultra 1 sous watchOS 26.6, depuis l’iPhone seul, avec l’appairage existant et un compte gratuit.
- Le Mac distant joint l’iPhone via Tailscale. Xcode signale toujours l’iPhone comme indisponible. WatchBridge exige un branchement USB initial pour préparer le Mode développeur. [Détails vérifiés](RESEARCH.md#préparation-du-mode-développeur-sans-xcode)
- Le provisionnement watchOS avec un compte gratuit et l’installation autorisée restent à confirmer pour l’environnement cible. La réinstallation, la gestion des mises à jour et le renouvellement dépendent de cette preuve.
- L’import direct via URL et feuille de partage, l’inspection complète des extensions, frameworks, profils et entitlements ainsi que la comparaison avec un appareil identifié restent à réaliser.
