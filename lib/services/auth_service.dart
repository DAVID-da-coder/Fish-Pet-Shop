import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> authState() => _auth.authStateChanges();

  // Sign up
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Auto-assign role
    String assignedRole = email == 'admin@example.com' ? 'admin' : 'user';

    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'photoUrl': '',
      'role': assignedRole,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await cred.user!.updateDisplayName(name);
    return cred.user;
  }

  // Sign in
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user;
  }

  // Google sign-in
  Future<User?> signInWithGoogle() async {
    final g = GoogleSignIn();
    final account = await g.signIn();
    if (account == null) return null;

    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );

    final res = await _auth.signInWithCredential(credential);

    final doc = _db.collection('users').doc(res.user!.uid);
    final snap = await doc.get();

    if (!snap.exists) {
      // Auto-assign role
      String assignedRole =
          res.user!.email == 'admin@example.com' ? 'admin' : 'user';

      await doc.set({
        'name': res.user!.displayName ?? '',
        'email': res.user!.email ?? '',
        'photoUrl': res.user!.photoURL ?? '',
        'role': assignedRole,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return res.user;
  }

  Future<void> signOut() async => _auth.signOut();
}
