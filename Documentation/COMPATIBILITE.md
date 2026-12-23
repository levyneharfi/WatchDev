# Compatibilité

| Élément | Attendu | Preuve |
|---|---|---|
| WatchDev sur iPhone | iOS 17+, exécutable appareil arm64 | Cible Xcode et vérification de l’IPA lors du build |
| Liquid Glass | iOS 26 et ultérieur | Contrôles natifs dans le code, SwiftUI standard et matériaux sous iOS antérieur |
| WatchDev Test | watchOS 10+, cible appareil | Projet Xcode et contrôle de l’IPA lors du build |
| Apple Watch Ultra 1 / watchOS 26.6 | Observation de l’appairage et aller-retour WatchConnectivity | Appairage observé sur l’iPhone. Réponse du compagnon et version watchOS lue depuis la montre en attente |
| Import | IPA iPhone avec ou sans Watch, ZIP d’un bundle Watch, .app.zip | Archives synthétiques, trois IPA produits par la CI et importation de WatchDev Test observée sur l’iPhone. La plateforme Mach-O distingue l’appareil du simulateur dans la version 0.1.1 |
| WatchDev sur l’iPhone de référence | Installation et lancement | Lancement confirmé par l’utilisateur. Détails du parcours et version à relever |
| Personal Team pour watchOS | Parcours dépendant de l’outillage et des capacités du profil | Parcours Apple documenté avec Xcode. Cas iPhone seul en attente |

GitHub indique que les runners standard sont gratuits pour les dépôts publics. Le workflow s’arrête au niveau du job pour un dépôt de visibilité privée. Codemagic annonce actuellement 250 minutes macOS M2 gratuites par mois pour les comptes individuels. Vérifiez le solde de votre compte avant d’utiliser le workflow de repli. [GitHub Actions](https://docs.github.com/billing/managing-billing-for-your-products/managing-billing-for-github-actions/about-billing-for-github-actions) · [Codemagic](https://codemagic.io/pricing/)
