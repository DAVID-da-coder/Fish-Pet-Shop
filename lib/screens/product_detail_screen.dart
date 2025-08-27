import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';

/// Detail page: big image, price, description, add to cart.
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product, required String productId});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWide = w >= 800;

    final image = Expanded(
      child: AspectRatio(
        aspectRatio: 16 / 12,
        child: Image.network(product.imageUrl, fit: BoxFit.cover),
      ),
    );

    final info = Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text("\$${product.price.toStringAsFixed(2)}",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).colorScheme.secondary)),
            const SizedBox(height: 16),
            const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              "Healthy, vibrant ${'${product.name}'} for your aquarium.\n"
              "Raised with care, shipped safely.\n\n"
              "Category: ${product.category}\n"
              "Care tips included.",
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => FirebaseService.instance.addToCart(product),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: isWide ? Row(children: [image, const SizedBox(width: 16), info]) : Column(children: [image, info]),
      ),
    );
  }
}
