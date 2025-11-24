// lib/services/recipe_service.dart

import 'package:dio/dio.dart';
import '../models/recipe.dart';

class RecipeService {
  final Dio _dio = Dio();
  
  // Ücretsiz API Adresi
  final String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // 1. Malzemeye göre tarif getiren fonksiyon
  Future<List<Recipe>> getRecipesByIngredient(String ingredient) async {
    try {
      final response = await _dio.get('$_baseUrl/filter.php', queryParameters: {
        'i': ingredient, 
      });

      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['meals'] == null) {
          return [];
        }

        List<dynamic> meals = data['meals'];
        return meals.map((json) => Recipe.fromJson(json)).toList();
      } else {
        print('Sunucu Hatası: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Bir hata oluştu: $e');
      return []; 
    }
  }

  // 2. Sadece Türk Mutfağını Getir 🇹🇷
  Future<List<Recipe>> getTurkishRecipes() async {
    try {
      final response = await _dio.get('$_baseUrl/filter.php?a=Turkish');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['meals'] == null) return [];

        List<dynamic> meals = data['meals'];
        return meals.map((json) => Recipe.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Hata: $e');
      return [];
    }
  }

  // 3. YENİ EKLENEN: Tarifin Detaylarını Getir (ID ile) 🔍
  // Tıklanan yemeğin ID'sini alıp detaylarını çeker.
  Future<Map<String, dynamic>?> getRecipeDetail(String id) async {
    try {
      final response = await _dio.get('$_baseUrl/lookup.php', queryParameters: {
        'i': id, // ID'ye göre arama
      });

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['meals'] == null) return null;
        
        // Detay verisini ham JSON olarak döndür (Model yapmadık çünkü çok karışık)
        return data['meals'][0];
      }
      return null;
    } catch (e) {
      print('Detay çekme hatası: $e');
      return null;
    }
  }
}