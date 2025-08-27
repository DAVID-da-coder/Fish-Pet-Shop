import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageProducts extends StatelessWidget {
  const ManageProducts({super.key});

  @override
  Widget build(BuildContext context) {
    final products = FirebaseFirestore.instance.collection('products').orderBy('name');

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Products')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: products.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No products'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final d = docs[i];
              final data = d.data();

              return ListTile(
                tileColor: Theme.of(context).colorScheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: CircleAvatar(
                  backgroundImage: (data['imageUrl'] ?? '').toString().isNotEmpty
                      ? NetworkImage(data['imageUrl'])
                      : null,
                  child: (data['imageUrl'] ?? '').toString().isEmpty ? const Icon(Icons.image_not_supported) : null,
                ),
                title: Text(data['name'] ?? ''),
                subtitle: Text('${data['category'] ?? ''} • \$${(data['price'] ?? 0).toString()}'),
                trailing: Wrap(spacing: 6, children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit),
                    onPressed: () => _openProductEditor(context, id: d.id, existing: data),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await _confirm(context, 'Delete product "${data['name']}"?');
                      if (ok) {
                        await d.reference.delete();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
                        }
                      }
                    },
                  ),
                ]),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openProductEditor(BuildContext context, {String? id, Map<String, dynamic>? existing}) async {
    final name = TextEditingController(text: existing?['name'] ?? '');
    final price = TextEditingController(text: (existing?['price'] ?? '').toString());
    final category = TextEditingController(text: existing?['category'] ?? '');
    final imageUrl = TextEditingController(text: existing?['imageUrl'] ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id == null ? 'Add Product' : 'Edit Product'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: price, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
            TextField(controller: category, decoration: const InputDecoration(labelText: 'Category')),
            TextField(controller: imageUrl, decoration: const InputDecoration(labelText: 'Image URL')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final p = double.tryParse(price.text.trim()) ?? 0;
              final data = {
                'name': name.text.trim(),
                'price': p,
                'category': category.text.trim(),
                'imageUrl': imageUrl.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              };
              final col = FirebaseFirestore.instance.collection('products');
              if (id == null) {
                await col.add({...data, 'createdAt': FieldValue.serverTimestamp()});
              } else {
                await col.doc(id).update(data);
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(BuildContext context, String msg) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm'),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );
    return r ?? false;
  }
}
