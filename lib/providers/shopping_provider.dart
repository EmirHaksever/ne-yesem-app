// lib/providers/shopping_provider.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart'; // Hive kütüphanesi
import '../models/shopping_item.dart'; // Yeni modelimizi buradan alıyoruz

class ShoppingListProvider with ChangeNotifier {
  // Artık geçici bir liste değil, Hive kutusunu kullanıyoruz
  final Box<ShoppingItem> _shoppingBox = Hive.box<ShoppingItem>('shoppingBox');

  // Listeyi istediğimizde kutudaki verileri veriyoruz
  List<ShoppingItem> get items => _shoppingBox.values.toList();

  // Listeye yeni malzeme ekle (Hive'a kaydet)
  void addIngredients(List<String> ingredients) {
    for (var ingredient in ingredients) {
      // Zaten var mı kontrolü
      if (!_shoppingBox.values.any((item) => item.name == ingredient)) {
        _shoppingBox.add(ShoppingItem(name: ingredient));
      }
    }
    notifyListeners();
  }

  // Tek bir ürün ekle (Manuel ekleme için)
  void addItem(String name) {
    if (name.isNotEmpty) {
      _shoppingBox.add(ShoppingItem(name: name));
      notifyListeners();
    }
  }

  // Ürünü sil (Hive'dan sil)
  void removeItem(int index) {
    _shoppingBox.deleteAt(index);
    notifyListeners();
  }

  // Tik atma / Kaldırma (Hive'da güncelle)
  void toggleItem(int index) {
    final item = _shoppingBox.getAt(index);
    if (item != null) {
      item.isChecked = !item.isChecked;
      item.save(); // Değişikliği veritabanına kaydet
      notifyListeners();
    }
  }

  // Listeyi Temizle (Hive'ı boşalt)
  void clearList() {
    _shoppingBox.clear();
    notifyListeners();
  }
}