// lib/widgets/material_list_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/material_item.dart';
import '../providers/material_provider.dart';

class MaterialListWidget extends StatelessWidget {
  const MaterialListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Malzeme listesini Provider'dan dinliyoruz
    final materialProvider = Provider.of<MaterialProvider>(context);
    final materials = materialProvider.selectedMaterials;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
      child: Wrap(
        spacing: 8.0, // Yatay boşluk
        runSpacing: 8.0, // Dikey boşluk
        children: materials.map((item) {
          return Chip(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            label: Text(
              item.name,
              style: const TextStyle(color: Color(0xFF2E2E2E), fontSize: 16),
            ),
            backgroundColor: Colors.grey.shade100,
            deleteIcon: const Icon(Icons.close, size: 18),
            onDeleted: () {
              // Malzeme silme
              materialProvider.removeMaterial(item);
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: Colors.grey.shade300),
            ),
          );
        }).toList(),
      ),
    );
  }
}