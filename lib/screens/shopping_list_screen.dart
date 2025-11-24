// lib/screens/shopping_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shoppingProvider = Provider.of<ShoppingListProvider>(context);
    final items = shoppingProvider.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alışveriş Listem 🛒', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Listeyi Temizle Butonu
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.red),
              onPressed: () {
                shoppingProvider.clearList();
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 10),
                  Text(
                    'Listen boş.\nTariflerden malzeme ekleyebilirsin!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: CheckboxListTile(
                    title: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 18,
                        decoration: item.isChecked ? TextDecoration.lineThrough : null,
                        color: item.isChecked ? Colors.grey : Colors.black,
                      ),
                    ),
                    value: item.isChecked,
                    activeColor: Colors.green,
                    secondary: IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                      onPressed: () {
                         shoppingProvider.removeItem(index);
                      },
                    ),
                    onChanged: (bool? value) {
                      shoppingProvider.toggleItem(index);
                    },
                  ),
                );
              },
            ),
       // Manuel Ekleme Butonu (Sağ alt köşe)
       floatingActionButton: FloatingActionButton(
         backgroundColor: Colors.green,
         child: const Icon(Icons.add),
         onPressed: () {
           _showAddDialog(context, shoppingProvider);
         },
       ),
    );
  }

  // Manuel Ekleme Penceresi
  void _showAddDialog(BuildContext context, ShoppingListProvider provider) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Malzeme Ekle'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Örn: Süt, Yumurta'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              provider.addItem(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}