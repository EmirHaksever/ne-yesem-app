// lib/providers/user_recipe_provider.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/user_recipe.dart';

class UserRecipeProvider with ChangeNotifier {
  // Listeyi değil, kutuyu kullanıyoruz
  final Box<UserRecipe> _recipeBox = Hive.box<UserRecipe>('userRecipesBox');

  // Listeyi istediğimizde kutudakileri veriyoruz
  List<UserRecipe> get myRecipes => _recipeBox.values.toList();

  void addRecipe(String title, String ingredients, String instructions, String imagePath) {
    final newRecipe = UserRecipe(
      id: DateTime.now().toString(),
      title: title,
      ingredients: ingredients,
      instructions: instructions,
      imagePath: imagePath,
    );

    _recipeBox.add(newRecipe); // Kutuya kaydet
    notifyListeners();
  }

  void deleteRecipe(String id) {
    // ID'ye göre bulup kutudan sil
    final key = _recipeBox.keys.firstWhere(
      (k) => _recipeBox.get(k)?.id == id, 
      orElse: () => null
    );
    
    if (key != null) {
      _recipeBox.delete(key);
      notifyListeners();
    }
  }
}