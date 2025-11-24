// lib/models/recipe.dart

import 'package:hive/hive.dart';

part 'recipe.g.dart'; // Bu dosya birazdan otomatik oluşacak, kırmızı yanması normal!

@HiveType(typeId: 0) // ID: 0
class Recipe {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final String imageUrl;

  Recipe({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? 'İsimsiz',
      imageUrl: json['strMealThumb'] ?? '',
    );
  }
}