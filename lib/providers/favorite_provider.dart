// lib/providers/favorite_provider.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/recipe.dart';

class FavoriteProvider with ChangeNotifier {
  // Listeyi değil, direkt veritabanı kutusunu referans alıyoruz
  final Box<Recipe> _favoritesBox = Hive.box<Recipe>('favoritesBox');

  // Favorileri istediğimizde kutudakileri veriyoruz
  List<Recipe> get favorites => _favoritesBox.values.toList();

  void toggleFavorite(Recipe recipe) {
    // Kutuda bu ID'ye sahip yemek var mı?
    final existingKey = _favoritesBox.keys.firstWhere(
      (k) => _favoritesBox.get(k)?.id == recipe.id, 
      orElse: () => null
    );

    if (existingKey != null) {
      _favoritesBox.delete(existingKey); // Varsa sil
    } else {
      _favoritesBox.add(recipe); // Yoksa ekle
    }
    notifyListeners();
  }

  bool isFavorite(Recipe recipe) {
    // Kutunun içindeki değerlerde bu ID var mı?
    return _favoritesBox.values.any((element) => element.id == recipe.id);
  }
}