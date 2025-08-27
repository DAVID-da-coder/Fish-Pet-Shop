import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class FirebaseService {
  FirebaseService._();
  static final instance = FirebaseService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid {
  print('Current user: ${_auth.currentUser}');
  return _auth.currentUser!.uid;
}


  // -------- PRODUCTS --------
  Stream<List<Product>> productsStream() {
    return _db.collection('products').orderBy('name').snapshots().map(
          (s) => s.docs.map((d) => Product.fromDoc(d.id, d.data())).toList(),
        );
  }

  // -------- CART --------
  Stream<List<CartItem>> cartStream() {
  return _db
      .collection('users')
      .doc(_uid)
      .collection('cart')
      .snapshots()
      .map((snapshot) {
    print('Cart snapshot docs: ${snapshot.docs.map((d) => d.data())}');
    return snapshot.docs.map((d) => CartItem.fromDoc(d.id, d.data())).toList();
  });
}


  Future<void> addToCart(Product p) async {
    final ref = _db.collection('users').doc(_uid).collection('cart').doc(p.id);
    final snap = await ref.get();
    if (snap.exists) {
      final qty = (snap.data()!['quantity'] ?? 1) as int;
      await ref.update({'quantity': qty + 1});
    } else {
      await ref.set({'name': p.name, 'price': p.price, 'quantity': 1});
    }
  }

  Future<void> decrementCart(String productId) async {
    final ref = _db.collection('users').doc(_uid).collection('cart').doc(productId);
    final snap = await ref.get();
    if (!snap.exists) return;
    final qty = (snap.data()!['quantity'] ?? 1) as int;
    if (qty <= 1) {
      await ref.delete();
    } else {
      await ref.update({'quantity': qty - 1});
    }
  }

  Future<void> removeFromCart(String productId) async {
    await _db.collection('users').doc(_uid).collection('cart').doc(productId).delete();
  }

  Future<void> clearCart() async {
    final batch = _db.batch();
    final q = await _db.collection('users').doc(_uid).collection('cart').get();
    for (final d in q.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  // -------- ORDERS --------
  Stream<QuerySnapshot<Map<String, dynamic>>> ordersStream() {
    return _db
        .collection('orders')
        .doc(_uid)
        .collection('user_orders')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> placeOrder(List<CartItem> items) async {
    if (items.isEmpty) {
      print('No items to place order'); // debug
      return;
    }

    final orderRef = _db.collection('orders').doc(_uid).collection('user_orders').doc();
    final batch = _db.batch();

    batch.set(orderRef, {
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'Pending',
      'total': items.fold<double>(0, (t, i) => t + (i.price * i.quantity)),
      'itemsCount': items.fold<int>(0, (t, i) => t + i.quantity),
    });

    final itemsColl = orderRef.collection('items');
    for (final i in items) {
      batch.set(itemsColl.doc(i.id), i.toMap());
    }

    // Clear cart
    final cartQ = await _db.collection('users').doc(_uid).collection('cart').get();
    for (final d in cartQ.docs) {
      batch.delete(d.reference);
    }

    await batch.commit();
    print('Order placed successfully: ${orderRef.id}'); // debug
  }
}
