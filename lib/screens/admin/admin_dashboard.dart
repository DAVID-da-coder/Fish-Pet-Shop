import 'package:flutter/material.dart';
import 'manage_products.dart';
import 'manage_orders.dart';
import 'manage_users.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = [
      _CardInfo('Manage Products', Icons.shopping_bag, const ManageProducts()),
      _CardInfo('Manage Orders', Icons.receipt_long, const ManageOrders()),
      _CardInfo('Manage Users', Icons.people, const ManageUsers()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: cards.length,
        itemBuilder: (_, i) {
          final c = cards[i];
          return InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => c.page)),
            child: Card(
              elevation: 2,
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(c.icon, size: 40),
                  const SizedBox(height: 12),
                  Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardInfo {
  final String title;
  final IconData icon;
  final Widget page;
  const _CardInfo(this.title, this.icon, this.page);
}
