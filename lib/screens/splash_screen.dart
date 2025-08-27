import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

// Dashboards
import 'admin/admin_dashboard.dart';
import 'home_tab.dart';

/// Simple animated splash that routes to login, admin, or user home based on auth state.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    _navigateUser();
  }

  Future<void> _navigateUser() async {
    // Wait a bit for the splash animation
    await Future.delayed(const Duration(milliseconds: 1100));

    final user = AuthService.instance.currentUser;

    if (user == null) {
      // No user logged in → Go to login
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      // User logged in → Check role from Firestore
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final role = snapshot.data()?['role'] ?? 'user';

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.background,
      body: Center(
        child: ScaleTransition(
          scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/fish.jpg',
                height: 300,
              ),
              const SizedBox(height: 12),
              Text(
                'Fish Pet Shop',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: cs.onBackground,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Healthy fish • Happy tanks',
                style: TextStyle(color: cs.onBackground.withOpacity(.7)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
