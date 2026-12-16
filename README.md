# Ne Yesem?

[English](README.en.md)

Eldeki malzemelerle yapılabilecek yemekleri bulmaya yönelik Flutter uygulaması. Tarif araması TheMealDB verilerini kullanır. Kullanıcılar favorilerini, alışveriş listelerini ve kendi tariflerini cihazda saklayabilir.

[Uygulamayı portföyde incele](https://emirhaksever.com/projeler/ne-yesem-flutter-tarif-uygulamasi) · [Ekran görüntüleri](https://emirhaksever.com/projeler/ne-yesem-flutter-tarif-uygulamasi#ekranlar)

<p align="center">
  <img src="docs/screens/neyesem-ana.jpg" width="32%" alt="neyesem ana">
  <img src="docs/screens/neyesem-alisveris.jpg" width="32%" alt="neyesem alisveris">
</p>

## Nasıl çalışıyor?

- [Tarif servisi](lib/services/recipe_service.dart) TheMealDB’den veri alır. Arama ilk malzemeyi temel alır.
- [Provider sınıfları](lib/providers) favoriler, alışveriş listesi ve kişisel tariflerin durumunu yönetir.
- [Uygulama başlangıcında](lib/main.dart) favoriler, alışveriş listesi ve kişisel tarifler için üç ayrı Hive kutusu açılır.

## Çalıştırma

Flutter SDK kurulu bir ortamda, proje dizininde aşağıdaki komutları çalıştırın.

```sh
flutter pub get
flutter test
flutter run
```

Yeni tarif aramak için internet bağlantısı gerekir. Kişisel tarifler cihazda saklanır.
