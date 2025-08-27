import 'package:fish_pet_shop/models/product.dart';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/cart_item.dart';

/// Cart page with quantity controls, responsive list, total footer.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: StreamBuilder<List<CartItem>>(
        stream: FirebaseService.instance.cartStream(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('Your cart is empty'));

          final total = items.fold<double>(0, (t, i) => t + (i.price * i.quantity));

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final it = items[i];
                    return ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      tileColor: cs.surface,
                      leading: CircleAvatar(child: Text(it.quantity.toString())),
                      title: Text(it.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text("\$${it.price.toStringAsFixed(2)} each"),
                      trailing: Wrap(
                        spacing: 6,
                        children: [
                          IconButton(
                            tooltip: 'Decrease',
                            onPressed: () => FirebaseService.instance.decrementCart(it.id),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          IconButton(
                            tooltip: 'Increase',
                            onPressed: () => FirebaseService.instance.addToCart(
                              // lightweight product stub (only id/name/price used)
                              // category/image not required for addToCart
                              // This avoids extra Firestore reads here.
                              Product(id: it.id, name: it.name, imageUrl: '', price: it.price, category: 'Unknown'),
                            ),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () => FirebaseService.instance.removeFromCart(it.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 8)],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text("\$${total.toStringAsFixed(2)}",
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/checkout'),
                        child: const Text('Proceed to checkout'),
                      ),
                    )
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
