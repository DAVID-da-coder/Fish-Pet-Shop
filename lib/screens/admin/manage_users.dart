import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageUsers extends StatelessWidget {
  const ManageUsers({super.key});

  @override
  Widget build(BuildContext context) {
    final usersCol = FirebaseFirestore.instance.collection('users');

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: usersCol.orderBy('email').snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No users'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final d = docs[i];
              final u = d.data();
              final role = (u['role'] ?? 'user').toString();
              final blocked = (u['blocked'] ?? false) as bool;
              final email = (u['email'] ?? '').toString();
              final name = (u['displayName'] ?? '').toString();

              return ListTile(
                tileColor: Theme.of(context).colorScheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: CircleAvatar(child: Text((name.isNotEmpty ? name[0] : email.isNotEmpty ? email[0] : '?').toUpperCase())),
                title: Text(name.isEmpty ? email : name),
                subtitle: Text('Role: $role • Blocked: $blocked'),
                trailing: Wrap(spacing: 6, children: [
                  ElevatedButton(
                    onPressed: () async {
                      final newRole = role == 'admin' ? 'user' : 'admin';
                      await d.reference.update({'role': newRole});
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Role -> $newRole')));
                      }
                    },
                    child: Text(role == 'admin' ? 'Make User' : 'Make Admin'),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await d.reference.update({'blocked': !blocked});
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(!blocked ? 'User blocked' : 'User unblocked')),
                        );
                      }
                    },
                    child: Text(blocked ? 'Unblock' : 'Block'),
                  ),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
