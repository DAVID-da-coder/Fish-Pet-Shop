import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

/// Home dashboard screen with:
/// - Greeting + quick actions
/// - Category filter chips
/// - Search bar
/// - Responsive products grid
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _cats = const ['All', 'Fish', 'Tanks', 'Food', 'Accessories'];
  String _selected = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if ((user?.photoURL ?? '').isNotEmpty)
              CircleAvatar(
                radius: w < 400 ? 16 : 20,
                backgroundImage: NetworkImage(user!.photoURL!),
              )
            else
              const CircleAvatar(child: Icon(Icons.person)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Hello, ${user?.displayName ?? 'Friend'}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/orders'),
              icon: const Icon(Icons.history)),
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/profile'),
              icon: const Icon(Icons.person)),
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/cart'),
              icon: const Icon(Icons.shopping_cart)),
        ],
      ),
      body: Column(
        children: [
          // Category chips
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, i) {
                final cat = _cats[i];
                final selected = cat == _selected;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _selected = cat),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _cats.length,
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search fish, tanks, food...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),

          // Product grid
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: FirebaseService.instance.productsStream(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var items = snap.data!;
                if (_selected != 'All') {
                  items =
                      items.where((p) => p.category == _selected).toList();
                }
                if (_query.isNotEmpty) {
                  items = items
                      .where((p) => p.name.toLowerCase().contains(_query))
                      .toList();
                }
                if (items.isEmpty) {
                  return const Center(child: Text('No products match'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  itemCount: items.length,
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260, // auto column count
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.65, // 👈 taller cards = no overflow
                  ),
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return ProductCard(
                      product: p,
                      onAdd: () =>
                          FirebaseService.instance.addToCart(p),
                      onOpen: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(
                            product: p,
                            productId: '', // pass real ID if needed
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Optional drawer on wide screens
      drawer: w >= 900
          ? Drawer(
              child: ListView(
                children: [
                  const DrawerHeader(child: Text('Fish Pet Shop')),
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Profile'),
                    onTap: () =>
                        Navigator.pushNamed(context, '/profile'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: const Text('Orders'),
                    onTap: () =>
                        Navigator.pushNamed(context, '/orders'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Logout'),
                    onTap: () async {
                      await AuthService.instance.signOut();
                      if (mounted) {
                        Navigator.pushReplacementNamed(
                            context, '/login');
                      }
                    },
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
