// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Hive kütüphanesi

// Modelleri import ediyoruz (Adapter'lar için gerekli)
import 'models/recipe.dart';
import 'models/shopping_item.dart';
import 'models/user_recipe.dart';

// Provider'ları import ediyoruz
import 'providers/material_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/shopping_provider.dart';
import 'providers/user_recipe_provider.dart';

// Ekranları import ediyoruz
import 'screens/home_screen.dart'; 
import 'screens/favorites_screen.dart';
import 'screens/shopping_list_screen.dart';

void main() async {
  // 1. Flutter'ın motorunu başlat
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Hive'ı (Veritabanını) Başlat
  await Hive.initFlutter();
  
  // 3. Adapter'ları Sisteme Tanıt (Veri tiplerini öğret)
  Hive.registerAdapter(RecipeAdapter());      // ID: 0
  Hive.registerAdapter(ShoppingItemAdapter()); // ID: 1
  Hive.registerAdapter(UserRecipeAdapter());   // ID: 2
  
  // 4. Kutuları (Tabloları) Aç
  // Uygulama açılmadan önce bu kutuların hazır olması lazım
  await Hive.openBox<Recipe>('favoritesBox');
  await Hive.openBox<ShoppingItem>('shoppingBox');
  await Hive.openBox<UserRecipe>('userRecipesBox');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MaterialProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()), 
        ChangeNotifierProvider(create: (_) => ShoppingListProvider()),
        ChangeNotifierProvider(create: (_) => UserRecipeProvider()),  
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ne Yesem?',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
      ),
      home: const MainNavigator(),
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;
  
  // Alt menüdeki sayfalar (Sıralama önemli)
  final List<Widget> _widgetOptions = <Widget>[
    const HomeScreen(),            // 0. İndeks: Ana Sayfa
    const FavoritesScreen(),       // 1. İndeks: Favoriler
    const ShoppingListScreen(),    // 2. İndeks: Alışveriş Listesi
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), label: 'Favoriler'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt_outlined), label: 'Alışveriş'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}