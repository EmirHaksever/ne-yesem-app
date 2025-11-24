// lib/widgets/material_input_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/material_provider.dart';

class MaterialInputWidget extends StatefulWidget {
  const MaterialInputWidget({super.key});

  @override
  State<MaterialInputWidget> createState() => _MaterialInputWidgetState();
}

class _MaterialInputWidgetState extends State<MaterialInputWidget> {
  final TextEditingController _controller = TextEditingController();

  void _addMaterial() {
    final materialName = _controller.text.trim();
    if (materialName.isNotEmpty) {
      // Provider üzerinden malzeme ekleme işlemini çağırıyoruz
      Provider.of<MaterialProvider>(context, listen: false).addMaterial(materialName);
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // "Elindeki Malzemeler" Başlığı
          const Text(
            'Elindeki Malzemeler',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E2E2E),
            ),
          ),
          const SizedBox(height: 15),

          // Malzeme Giriş Çubuğu ve Ekle Butonu
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _addMaterial(), // Enter'a basınca ekle
                    decoration: const InputDecoration(
                      hintText: 'Domates, Kıyma vb.',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _addMaterial,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 24),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}