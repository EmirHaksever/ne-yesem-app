# Ne Yesem?

[Türkçe](README.md)

A Flutter recipe app for deciding what to cook with the ingredients on hand. The app searches TheMealDB and keeps favorites, shopping lists and personal recipes in separate Hive boxes on the device.

[Interactive demo](https://emirhaksever.com/projeler/ne-yesem-flutter-tarif-uygulamasi) · [Recipe service](lib/services/recipe_service.dart) · [State management](lib/providers) · [Tests](test/widget_test.dart)

<p align="center">
  <img src="docs/screens/neyesem-ana.jpg" width="32%" alt="neyesem ana">
  <img src="docs/screens/neyesem-alisveris.jpg" width="32%" alt="neyesem alisveris">
</p>

## Local development

With Flutter installed, run these commands from the repository root. Recipe search requires an internet connection.

```sh
flutter pub get
flutter test
flutter run
```

The tests cover ingredient deduplication, removing an ingredient and mapping complete or partial API responses to recipes.
