// lib/models/material_item.dart

// Malzeme verisini tutacak model sınıfı
class MaterialItem {
  final String name;
  // Opsiyonel olarak ileride miktar/birim tutmak için kullanılabilir
  final String unit; 
  
  MaterialItem({required this.name, this.unit = 'Adet'});
  
  // Eşitlik kontrolü (Zaten ekli olup olmadığını anlamak için faydalı)
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is MaterialItem &&
      other.name.toLowerCase() == name.toLowerCase();
  }

  @override
  int get hashCode => name.hashCode;
}