# Installer et tester depuis l’iPhone

## Préparer le premier diagnostic

1. Dans Safari, ouvrez [GitHub Actions](https://github.com/levyneharfi/WatchDev/actions/workflows/watchdev.yml) avec une session GitHub.
2. Choisissez une exécution réussie et téléchargez l’artefact `WatchDev-diagnostic-unsigned`. Dans Fichiers, touchez le ZIP téléchargé pour le décompresser.
3. Dans SideInstaller, sélectionnez **Install Custom IPA**, puis **WatchDev-unsigned.ipa**.
4. Suivez les écrans de signature et d’installation de SideInstaller. Utilisez votre compte Apple dans l’interface de l’outil et validez les demandes Apple qui vous concernent.
5. Ouvrez **WatchDev**, puis **Diagnostics** et **Réessayer**. Via **Partager le rapport**, transmettez le résultat si vous souhaitez poursuivre la validation.

Ce parcours doit encore être confirmé sur votre iPhone. Un IPA non signé contient déjà le binaire compilé. SideInstaller assure la préparation de la signature et l’installation iOS.

## Vérifier l’Apple Watch Ultra

Laissez la montre à proximité de l’iPhone et vérifiez que l’app Apple Watch la présente comme appairée. Dans WatchDev, relevez **Session** et **Appairage iPhone**. Une session active et un appairage positif confirment l’observation via le framework sur cet iPhone. Le modèle précis et la version de watchOS seront à relever dans les réglages de la montre pour le premier essai.

Vérifiez **Réglages → Confidentialité et sécurité → Mode développeur** sur la montre. Si le réglage apparaît, suivez les invitations de la montre pour l’activation, le redémarrage et la confirmation finale. Si le réglage est absent, relevez ce résultat. [Procédure Apple](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)

Si le compagnon WatchDev Test est installé et ouvert sur la montre via un parcours pris en charge, ouvrez le variant compagnon sur l’iPhone et touchez **Envoyer un test**. Relevez l’heure du retour et la version de watchOS reçue. Ouvrez **WatchDev Test** sur la montre, incrémentez le compteur puis quittez et relancez l’app pour vérifier la sauvegarde.

## Examiner une archive

Enregistrez l’IPA ou le ZIP dans Fichiers depuis Safari ou GitHub Releases. Dans **Applications**, touchez **Importer depuis Fichiers**, puis sélectionnez l’archive. Ouvrez le détail du candidat watchOS pour relever son identifiant, sa version, ses architectures et l’OS minimal déclaré. Le rapport expose les contrôles restant à effectuer.

## Dépannage

| Symptôme | Action |
|---|---|
| Le téléchargement est un ZIP | Décompressez l’artefact dans Fichiers, puis choisissez le fichier `.ipa`. |
| SideInstaller refuse l’IPA | Relevez sa version et le texte de l’erreur. Évitez les actions de révocation et les changements d’appairage pendant le diagnostic. |
| La session échoue | Vérifiez l’appairage dans l’app Apple Watch, ouvrez WatchDev au premier plan puis relancez **Réessayer**. Partagez le rapport si le problème persiste. |
| Le compagnon reste injoignable | Vérifiez qu’il est installé sur la montre et qu’il est ouvert à l’écran. Reprenez la mesure depuis la variante iPhone compagnon. |
| Aucun composant watchOS reconnu | Vérifiez auprès de l’éditeur que le téléchargement contient un bundle watchOS compilé pour la montre. |
