import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/cart_item.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: StreamBuilder<List<CartItem>>(
        stream: FirebaseService.instance.cartStream(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('No items to checkout'));

          final total = items.fold<double>(0, (t, i) => t + (i.price * i.quantity));

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final it = items[i];
                      return ListTile(
                        title: Text(it.name),
                        subtitle: Text("${it.quantity} × \$${it.price.toStringAsFixed(2)}"),
                        trailing: Text("\$${(it.price * it.quantity).toStringAsFixed(2)}"),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text("\$${total.toStringAsFixed(2)}",
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Place order'),
                    onPressed: () async {
                      await FirebaseService.instance.placeOrder(items);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Order placed!')),
                        );
                        Navigator.popUntil(context, ModalRoute.withName('/home'));
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
