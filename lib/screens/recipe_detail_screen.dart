// lib/screens/recipe_detail_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:translator/translator.dart'; // Çeviri paketi
import 'package:provider/provider.dart'; // Provider paketi
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../providers/favorite_provider.dart';
import '../providers/shopping_provider.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe; // Listeden tıklanan tarif bilgisi

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final RecipeService _recipeService = RecipeService();
  final GoogleTranslator translator = GoogleTranslator();
  
  bool _isLoading = true;
  Map<String, dynamic>? _detailData; // API'den gelen detaylı veri

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  // Servisten detayları çekiyoruz
  Future<void> _fetchDetail() async {
    final data = await _recipeService.getRecipeDetail(widget.recipe.id);
    if (mounted) {
      setState(() {
        _detailData = data;
        _isLoading = false;
      });
    }
  }

  // API malzemeleri temiz bir liste haline getiren fonksiyon:
  List<String> _getIngredients() {
    if (_detailData == null) return [];
    List<String> ingredients = [];
    
    for (int i = 1; i <= 20; i++) {
      final ingredient = _detailData!['strIngredient$i'];
      final measure = _detailData!['strMeasure$i'];

      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        if (measure != null && measure.toString().trim().isNotEmpty) {
          ingredients.add('$measure $ingredient');
        } else {
          ingredients.add(ingredient);
        }
      }
    }
    return ingredients;
  }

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
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            // Favori Butonu
            child: Consumer<FavoriteProvider>(
              builder: (context, favoriteProvider, child) {
                final isFav = favoriteProvider.isFavorite(widget.recipe);
                return IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : Colors.grey,
                  ),
                  onPressed: () {
                    favoriteProvider.toggleFavorite(widget.recipe);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isFav ? 'Favorilerden çıkarıldı' : 'Favorilere eklendi ❤️'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Büyük Resim
                  Hero(
                    tag: widget.recipe.id, 
                    child: CachedNetworkImage(
                      imageUrl: widget.recipe.imageUrl,
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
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
                        
                        // Başlık (Otomatik Çevrili)
                        FutureBuilder<Translation>(
                          future: translator.translate(widget.recipe.name, to: 'tr'),
                          builder: (context, snapshot) {
                            return Text(
                              snapshot.hasData ? snapshot.data!.text : widget.recipe.name,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E2E2E),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // --- MALZEMELER BAŞLIĞI VE BUTONU ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Malzemeler',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                            // Alışveriş Listesine Ekle Butonu
                            ElevatedButton.icon(
                              onPressed: () async {
                                final rawIngredients = _getIngredients();
                                
                                if (rawIngredients.isNotEmpty) {
                                  // Bilgi mesajı
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Malzemeler Türkçeye çevriliyor... ⏳'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );

                                  List<String> translatedList = [];

                                  // Çeviri Döngüsü
                                  for (var item in rawIngredients) {
                                    var translation = await translator.translate(item, to: 'tr');
                                    translatedList.add(translation.text);
                                  }
                                  
                                  // Provider'a ekle
                                  if (context.mounted) {
                                    Provider.of<ShoppingListProvider>(context, listen: false)
                                        .addIngredients(translatedList);
                                    
                                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Malzemeler Türkçe olarak eklendi! 🇹🇷🛒'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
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
                        
                        // Malzeme Listesi
                        ..._getIngredients().map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FutureBuilder<Translation>(
                                  future: translator.translate(item, to: 'tr'),
                                  builder: (context, snapshot) {
                                    return Text(
                                      snapshot.hasData ? snapshot.data!.text : item,
                                      style: const TextStyle(fontSize: 16),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        )),

                        const SizedBox(height: 25),

                        // --- YAPILIŞI BÖLÜMÜ ---
                        const Text(
                          'Yapılışı',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        const SizedBox(height: 10),

                        // Tarif Adımları
                        FutureBuilder<Translation>(
                          future: translator.translate(_detailData?['strInstructions'] ?? '', to: 'tr'),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Text("Çevriliyor...", style: TextStyle(color: Colors.grey));
                            }
                            return Text(
                              snapshot.data!.text,
                              style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                            );
                          },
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