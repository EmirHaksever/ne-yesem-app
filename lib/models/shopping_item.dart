// lib/models/shopping_item.dart

import 'package:hive/hive.dart';

part 'shopping_item.g.dart'; 

@HiveType(typeId: 1)
// DİKKAT: Buraya 'extends HiveObject' ekledik 👇
class ShoppingItem extends HiveObject { 
  @HiveField(0)
  final String name;

  @HiveField(1)
  bool isChecked;

  ShoppingItem({required this.name, this.isChecked = false});
}