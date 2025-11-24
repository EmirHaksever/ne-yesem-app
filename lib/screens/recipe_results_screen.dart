// lib/screens/recipe_results_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:translator/translator.dart'; 
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../screens/recipe_detail_screen.dart';

class RecipeResultsScreen extends StatefulWidget {
  final List<String> ingredients;
  // Artık varsayılan olarak TRUE yapıyoruz ki hep Türk mutfağı çalışsın
  final bool isTurkishCuisine; 

  const RecipeResultsScreen({
    super.key, 
    this.ingredients = const [], 
    this.isTurkishCuisine = true, // <--- DİKKAT: Varsayılanı TRUE yaptık
  });

  @override
  State<RecipeResultsScreen> createState() => _RecipeResultsScreenState();
}

class _RecipeResultsScreenState extends State<RecipeResultsScreen> {
  final RecipeService _recipeService = RecipeService();
  final GoogleTranslator translator = GoogleTranslator();
  
  bool _isLoading = true;
  List<Recipe> _recipes = [];

  @override
  void initState() {
    super.initState();
    _fetchRecipes();
  }

  Future<void> _fetchRecipes() async {
    List<Recipe> fetchedRecipes = [];

    // 1. ADIM: Önce tüm Türk yemeklerini çekiyoruz
    // (Kullanıcı malzeme girmese bile önce Türk yemekleri gelecek)
    if (widget.isTurkishCuisine) {
       fetchedRecipes = await _recipeService.getTurkishRecipes();
       
       // 2. ADIM: Eğer kullanıcı bir malzeme yazdıysa (Örn: Tavuk)
       // Türk yemekleri listesinin içinde arama yapıyoruz (Filtreleme)
       if (widget.ingredients.isNotEmpty) {
         final searchKeyword = widget.ingredients.first.toLowerCase();
         
         // Basit İngilizce karşılıkları (API isimleri İngilizce olduğu için)
         String englishKeyword = searchKeyword;
         if(searchKeyword.contains('tavuk')) englishKeyword = 'chicken';
         if(searchKeyword.contains('et') || searchKeyword.contains('kıyma')) englishKeyword = 'beef';
         if(searchKeyword.contains('kuzu')) englishKeyword = 'lamb';
         if(searchKeyword.contains('patates')) englishKeyword = 'potato';
         if(searchKeyword.contains('patlıcan')) englishKeyword = 'eggplant';
         if(searchKeyword.contains('yoğurt')) englishKeyword = 'yogurt';

         // Listeyi filtrele: İsminin içinde bu kelime geçenleri tut
         fetchedRecipes = fetchedRecipes.where((recipe) {
           final recipeNameLower = recipe.name.toLowerCase();
           return recipeNameLower.contains(englishKeyword) || 
                  recipeNameLower.contains(searchKeyword);
         }).toList();
       }
    } 
    // Eğer Türk mutfağı modu kapalıysa (Dünya mutfağı seçeneği için)
    else if (widget.ingredients.isNotEmpty) {
       // ... Eski dünya mutfağı arama kodları burada kalabilir ...
       // Şimdilik burayı boş geçiyorum çünkü odak noktamız Türk mutfağı.
    }

    setState(() {
      _recipes = fetchedRecipes;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Başlık dinamik olsun
    String title = 'Türk Mutfağı 🇹🇷';
    if (widget.ingredients.isNotEmpty) {
      title += ' (${widget.ingredients.first})';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recipes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off, size: 60, color: Colors.grey),
                      const SizedBox(height: 10),
                      Text(
                        widget.ingredients.isNotEmpty 
                        ? 'Bu malzemeyle Türk tarifi bulamadık.\nBaşka bir malzeme dener misin?' 
                        : 'Tarif bulunamadı.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = _recipes[index];
                    return _buildRecipeCard(recipe);
                  },
                ),
    );
  }
    
  Widget _buildRecipeCard(Recipe recipe) {
    // GestureDetector: Tıklamayı algılar
    return GestureDetector(
      onTap: () {
        // Detay sayfasına git
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Resim (Hero animasyonu ekledik)
            Hero(
              tag: recipe.id, // Detay sayfasındaki tag ile aynı olmalı
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                ),
                child: CachedNetworkImage(
                  imageUrl: recipe.imageUrl,
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[200]),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
            
            // Yazılar
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Çevirili İsim
                    FutureBuilder<Translation>(
                      future: translator.translate(recipe.name, to: 'tr'),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Text(
                            snapshot.data!.text, 
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                          );
                        }
                        return Text(
                          recipe.name, 
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.timer, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('${(recipe.name.length * 5) % 60 + 15} dk', style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  } }