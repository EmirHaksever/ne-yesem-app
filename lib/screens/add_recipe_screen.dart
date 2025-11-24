// lib/screens/add_recipe_screen.dart

import 'dart:io'; // Dosya işlemleri için
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Resim seçici
import 'package:provider/provider.dart';
import '../providers/user_recipe_provider.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _titleController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _instructionsController = TextEditingController();
  
  File? _selectedImage; // Seçilen resmi burada tutacağız

  // Galeriden Resim Seçme Fonksiyonu
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
    }
  }

  // Kaydetme Fonksiyonu
  void _saveRecipe() {
    if (_titleController.text.isEmpty || 
        _ingredientsController.text.isEmpty || 
        _instructionsController.text.isEmpty ||
        _selectedImage == null) {
      
      // Eksik bilgi varsa uyarı ver
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun ve resim seçin!')),
      );
      return;
    }

    // Provider'a kaydet
    Provider.of<UserRecipeProvider>(context, listen: false).addRecipe(
      _titleController.text,
      _ingredientsController.text,
      _instructionsController.text,
      _selectedImage!.path,
    );

    Navigator.pop(context); // Sayfayı kapat
    
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarifiniz başarıyla eklendi! 🎉')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Tarif Ekle 📝', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- RESİM SEÇME ALANI ---
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey[400]!),
                  image: _selectedImage != null 
                    ? DecorationImage(
                        image: FileImage(_selectedImage!), // Seçilen resmi göster
                        fit: BoxFit.cover,
                      )
                    : null,
                ),
                child: _selectedImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                          SizedBox(height: 10),
                          Text('Tarif Resmi Ekle', style: TextStyle(color: Colors.grey)),
                        ],
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // --- İSİM ---
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Yemeğin Adı',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.restaurant_menu),
              ),
            ),
            const SizedBox(height: 15),

            // --- MALZEMELER ---
            TextField(
              controller: _ingredientsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Malzemeler (Alt alta yazın)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.list),
              ),
            ),
            const SizedBox(height: 15),

            // --- YAPILIŞI ---
            TextField(
              controller: _instructionsController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Yapılışı',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 25),

            // --- KAYDET BUTONU ---
            ElevatedButton(
              onPressed: _saveRecipe,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Tarif Defterime Kaydet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}