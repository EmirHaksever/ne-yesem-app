// lib/screens/user_recipe_detail_screen.dart

import 'dart:io'; // Telefondaki resmi okumak için
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Provider ekledik
import '../models/user_recipe.dart';
import '../providers/shopping_provider.dart'; // Alışveriş listesi için

class UserRecipeDetailScreen extends StatelessWidget {
  final UserRecipe recipe;

  const UserRecipeDetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Resim (Telefondan)
            SizedBox(
              height: 300,
              width: double.infinity,
              child: Image.file(
                File(recipe.imagePath),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                   return Container(
                     color: Colors.grey[300],
                     child: const Center(child: Icon(Icons.broken_image, size: 50)),
                   );
                },
              ),
            ),

            // 2. İçerik Alanı
            Container(
              transform: Matrix4.translationValues(0, -20, 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Başlık
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E2E2E),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- MALZEMELER VE ALIŞVERİŞ BUTONU ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Malzemeler',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      // Listeye Ekle Butonu
                      ElevatedButton.icon(
                        onPressed: () {
                          // Kullanıcı malzemeleri alt alta (Enter ile) yazmıştı.
                          // Biz de bunları satır satır ayırıp listeye çeviriyoruz.
                          List<String> ingredientsList = recipe.ingredients.split('\n');
                          
                          // Boş satırları temizle
                          ingredientsList = ingredientsList.where((i) => i.trim().isNotEmpty).toList();

                          if (ingredientsList.isNotEmpty) {
                             Provider.of<ShoppingListProvider>(context, listen: false)
                                 .addIngredients(ingredientsList);
                             
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(
                                 content: Text('Malzemeler listeye eklendi! 🛒'),
                                 backgroundColor: Colors.green,
                               ),
                             );
                          }
                        },
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text('Listeye Ekle'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Malzemeleri Göster
                  Text(
                    recipe.ingredients,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  
                  const SizedBox(height: 25),

                  // Yapılışı
                  const Text(
                    'Yapılışı',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recipe.instructions,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}