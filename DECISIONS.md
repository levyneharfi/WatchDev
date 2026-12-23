# Décisions

- Le premier artefact est une app iPhone autonome. Ce périmètre permet de vérifier l’installation de WatchDev et l’observation iOS avant d’exiger un déploiement watchOS.
- Le test de communication repose sur une cible compagnon distincte et sur le retour d’un identifiant de requête dans une réponse réelle WatchConnectivity.
- iOS 17 et watchOS 10 sont les cibles de déploiement choisies. Xcode 26 donne accès au Liquid Glass natif, avec boutons et matériaux SwiftUI sur iOS antérieur.
- L’importation utilise ZIPFoundation, déjà conçu pour la lecture ZIP. Aucun moteur Rust n’est requis pour ce jalon.
- La première analyse conserve uniquement ses métadonnées. Elle annonce les contrôles restant nécessaires avant une tentative d’installation.
- La compilation utilise un runner GitHub macOS standard sur le dépôt public existant. Codemagic est configuré pour une exécution manuelle sur un compte individuel disposant de minutes gratuites.
