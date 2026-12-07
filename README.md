# Céléa Events
Projet pédagogique indépendant — catalogue de prestations événementielles en français. Aucun lien officiel avec la marque. Tarifs fictifs et illustrations originales dessinées pour ce projet.

## Installation Windows
Ouvrir PowerShell dans le dossier contenant pubspec.yaml. Flutter stable récent (RadioGroup et CardThemeData nécessaires), Chrome et Android SDK pour Android.

```powershell
flutter doctor -v
flutter create --platforms=android,web --project-name celea_events .
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter build web
flutter build apk --debug
```
La commande flutter create génère les fichiers Android/Gradle et complète le squelette web avec la version locale du SDK. Le dossier Android n'est pas pré-généré dans cette livraison. Vérifier les modifications avant commit. Pour Android, utiliser `flutter devices` puis `flutter run -d <identifiant>`.

Contacts désactivés par défaut. Pour tester avec un numéro que vous contrôlez (chiffres internationaux sans +) et un compte autorisé : `flutter run -d chrome --dart-define=DEMO_PHONE=VOTRE_NUMERO --dart-define=DEMO_INSTAGRAM=VOTRE_COMPTE`. Aucun envoi automatique. Les appels tel: dépendent du système.

## Fonctionnalités
Catalogue, recherche, filtres, CRUD, favoris, galerie, gestes, liens externes. Données en mémoire : tout changement disparaît au redémarrage complet. Images locales illustratives, pas des photographies commerciales. Les captures réelles restent à produire.

## Architecture
- main.dart : thème et point d'entrée.
- models/service.dart : modèle et catégories.
- screens/catalog_screen.dart : état central, CRUD, filtres et navigation.
- screens/service_details.dart : détails et liens externes.
- screens/add_service.dart : formulaire réutilisable et validation.
- screens/favorites_screen.dart : favoris.
- widgets/service_card.dart : carte et gestes.
- widgets/service_image.dart : image locale ou octets.
- widgets/sidebar.dart : navigation adaptative.
- test/widget_test.dart : scénarios de tests non exécutés.
- docs/ : livrables pédagogiques.

## Validation
Flutter et Dart absents de l'environnement de création. Aucune compilation, analyse, exécution de tests ni capture réelle effectuée. Les cinq commandes demandées restent à exécuter. Le code utilise SliverGrid avec SliverChildBuilderDelegate (construction paresseuse) et ListView.builder dans les favoris. Les tests peuvent nécessiter des ajustements de défilement selon le SDK.

## GitHub
Créer un dépôt public vide `celea-events` sur https://github.com/new (sans README initial). Ne jamais publier de contacts privés ni de clés. Dans PowerShell :
```powershell
git init
git add .gitignore pubspec.yaml lib assets web README.md
git commit -m "Add event catalogue and service management"
git add docs test
git commit -m "Add academic reports and widget test scenarios"
# Après génération et vérification des plateformes seulement :
git add android web pubspec.lock
git commit -m "Configure Android and web platforms"
git branch -M main
git remote add origin https://github.com/VOTRE_COMPTE/celea-events.git
git push -u origin main
```
Après les tests réels, corriger les erreurs et ajouter un commit décrivant uniquement les corrections réellement effectuées. Aucun historique n'est fourni ou simulé.

## Références
https://docs.flutter.dev/ • https://pub.dev/packages/image_picker • https://pub.dev/packages/url_launcher • https://docs.github.com/en/repositories


## Mise à jour : photos et persistance
Les cinq photos réelles remplacent les images de démonstration. Les prestations, favoris et images choisies sont sauvegardés localement avec SharedPreferences. Sur Chrome, utiliser le même port (flutter run -d chrome --web-port=8080). Le stockage du navigateur est limité et peut être effacé. Les données déjà enregistrées peuvent prendre priorité sur les images initiales. Exécuter flutter pub get, flutter analyze et flutter test. Cette version fusionnée n’a pas été compilée dans notre environnement.
