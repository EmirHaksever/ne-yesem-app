// lib/models/user_recipe.dart

import 'package:hive/hive.dart';

part 'user_recipe.g.dart'; // Otomatik oluşacak

@HiveType(typeId: 2) // ID: 2
class UserRecipe {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String ingredients;
  
  @HiveField(3)
  final String instructions;
  
  @HiveField(4)
  final String imagePath;

  UserRecipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.instructions,
    required this.imagePath,
  });
}