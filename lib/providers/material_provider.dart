// lib/providers/material_provider.dart

import 'package:flutter/material.dart';
import '../models/material_item.dart';

class MaterialProvider with ChangeNotifier {
  // Seçilen malzemelerin listesini özel (private) olarak saklıyoruz.
  final List<MaterialItem> _selectedMaterials = [];

  // Dışarıdan sadece okunabilir (getter) erişim sağlıyoruz.
  List<MaterialItem> get selectedMaterials => _selectedMaterials;

  // Yeni malzeme ekleme işlevi
  void addMaterial(String name) {
    final newItem = MaterialItem(name: name.trim());
    
    // Malzemenin zaten ekli olup olmadığını kontrol et.
    if (_selectedMaterials.any((item) => item.name.toLowerCase() == newItem.name.toLowerCase())) {
      // Eğer zaten ekliyse ekleme yapma ve çık.
      return; 
    }
    
    // Listeye yeni malzemeyi ekle
    _selectedMaterials.add(newItem);
    
    // Bu metod, listeyi dinleyen tüm widget'lara arayüzü yeniden çizme sinyali gönderir.
    notifyListeners(); 
  }

  // Malzeme silme işlevi
  void removeMaterial(MaterialItem item) {
    _selectedMaterials.remove(item);
    
    // Arayüze güncelleme sinyali gönder.
    notifyListeners(); 
  }
  
  // Tüm malzemeleri temizleme işlevi (İleride kullanılabilir)
  void clearMaterials() {
      _selectedMaterials.clear();
      notifyListeners();
  }
}