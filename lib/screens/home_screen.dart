// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/material_input_widget.dart';
import '../widgets/material_list_widget.dart';
import '../providers/material_provider.dart';
import 'recipe_results_screen.dart';
import 'add_recipe_screen.dart'; 
import '../providers/user_recipe_provider.dart'; 
import 'dart:io'; 
import 'user_recipe_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // 1. Başlık Bölümü
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 48, bottom: 20, left: 20, right: 20),
      alignment: Alignment.centerLeft,
      child: const Text(
        'Ne Yesem?',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2E2E2E),
        ),
      ),
    );
  }

  // 2. Arama Çubuğu ve Görsel Bölümü
  Widget _buildSearchAndImageSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Arama Çubuğu (Görsel amaçlı)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Malzemelerimi Girin',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.search, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // İnternetten Yemek Görseli
          ClipRRect(
            borderRadius: BorderRadius.circular(15.0),
            child: Image.network(
              'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', 
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 150,
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                 return Container(
                  height: 150,
                  color: Colors.grey[300],
                  child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                );
              },
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // 3. Tarifleri Bul Butonu (TÜRK MUTFAĞI AYARLI)
  Widget _buildFindRecipesButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: () {
            // Malzemeleri alıyoruz
            final provider = Provider.of<MaterialProvider>(context, listen: false);
            final materials = provider.selectedMaterials.map((e) => e.name).toList();

            // İstersen malzeme kontrolü yapabilirsin, ama Türk mutfağını
            // malzeme girmeden de görmek isteyebilirler diye kontrolü kaldırdım.
            
            // Sayfaya Git
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecipeResultsScreen(
                  ingredients: materials,
                  isTurkishCuisine: true, // <--- ARTIK HEP TÜRK YEMEKLERİ
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 5,
          ),
          child: const Text(
            'Tarif Bul',
            style: TextStyle(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildHeader(context),
            _buildSearchAndImageSection(context),
            const MaterialInputWidget(), 
            const MaterialListWidget(), 
            _buildFindRecipesButton(context),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Benim Tariflerim 📒',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  // Tarif Ekle Butonu
                  IconButton(
                    onPressed: () {
                       Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddRecipeScreen()),
                      );
                    },
                    icon: const Icon(Icons.add_circle, color: Colors.green, size: 30),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 10),

            // Kendi Tariflerimin Listesi
            Consumer<UserRecipeProvider>(
              builder: (context, userRecipeProvider, child) {
                final myRecipes = userRecipeProvider.myRecipes;

                if (myRecipes.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(
                      child: Text(
                        'Henüz kendi tarifini eklemedin.\nYukarıdaki + butonuna basarak ekle!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true, // Scroll içinde scroll olmaması için
                  physics: const NeverScrollableScrollPhysics(), // Ana sayfa kaydırılınca bu da kayar
                  itemCount: myRecipes.length,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemBuilder: (context, index) {
                    final recipe = myRecipes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserRecipeDetailScreen(recipe: recipe),
                            ),
                          );
                        },
                        // Resmi Göster (Telefondan)
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(recipe.imagePath),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(recipe.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          recipe.ingredients, 
                          maxLines: 1, 
                          overflow: TextOverflow.ellipsis
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                             userRecipeProvider.deleteRecipe(recipe.id);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}