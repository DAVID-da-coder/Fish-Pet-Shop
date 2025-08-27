import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageOrders extends StatelessWidget {
  const ManageOrders({super.key});

  @override
  Widget build(BuildContext context) {
    // All user orders across users by collection group query:
    final orders = FirebaseFirestore.instance
        .collectionGroup('user_orders')
        .orderBy('createdAt', descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Orders')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: orders.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No orders'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final d = docs[i];
              final data = d.data();
              final total = (data['total'] as num?)?.toDouble() ?? 0;
              final status = (data['status'] ?? 'Pending').toString();

              return ListTile(
                tileColor: Theme.of(context).colorScheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: Text('Order ${d.id.substring(0, 6).toUpperCase()}'),
                subtitle: Text('Status: $status • Total: \$${total.toStringAsFixed(2)}'),
                onTap: () => _openOrderDetail(context, d.reference),
                trailing: PopupMenuButton<String>(
                  onSelected: (s) => d.reference.update({'status': s}),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'Pending', child: Text('Pending')),
                    PopupMenuItem(value: 'Processing', child: Text('Processing')),
                    PopupMenuItem(value: 'Shipped', child: Text('Shipped')),
                    PopupMenuItem(value: 'Delivered', child: Text('Delivered')),
                    PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                  ],
                  child: Chip(label: Text(status)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openOrderDetail(BuildContext context, DocumentReference orderRef) async {
    final itemsRef = orderRef.collection('items');
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Order Items'),
        content: SizedBox(
          width: 400,
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: itemsRef.snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final items = snap.data!.docs;
              if (items.isEmpty) return const Text('No items');
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: items.map((it) {
                  final m = it.data();
                  final qty = (m['quantity'] ?? 0) as int;
                  final price = (m['price'] as num?)?.toDouble() ?? 0;
                  return ListTile(
                    dense: true,
                    title: Text(m['name'] ?? ''),
                    subtitle: Text('$qty × \$${price.toStringAsFixed(2)}'),
                    trailing: Text('\$${(qty * price).toStringAsFixed(2)}'),
                  );
                }).toList(),
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}
