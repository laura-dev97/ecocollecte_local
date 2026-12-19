# EcoCollecte

Application mobile Flutter de gestion des collectes, utilisable hors ligne.

## Assistant hors ligne

L’assistant est accessible depuis l’icône de discussion après connexion. Il
utilise une FAQ intégrée à l’application pour répondre aux questions sur les
tarifs, les demandes, les paiements, les tournées et les incidents. Aucune
requête réseau ni aucun serveur ne sont utilisés. Les réponses sont limitées
aux informations prévues dans cette FAQ ; une question non reconnue reçoit une
réponse de repli.

## Générer les APK Android

Depuis la racine du projet, exécuter :

```powershell
flutter build apk --release --split-per-abi --target-platform android-arm64
```

L’APK à remettre se trouve dans
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Il est destiné aux
téléphones Android récents 64 bits ARM (la majorité des modèles récents).
L’option `useLegacyPackaging` compresse les bibliothèques natives dans l’APK
pour réduire sa taille ; Android les extrait à l’installation.

La compilation testée produit un APK arm64 de 8 299 406 octets (8,30 Mo /
7,91 Mio), inférieur à la limite de 10 Mo. Vérifier la taille du fichier après
chaque nouvelle compilation.

## Développement

```powershell
flutter pub get
flutter test
```
