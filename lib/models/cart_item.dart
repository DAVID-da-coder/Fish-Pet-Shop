class CartItem {
  final String id; // productId
  final String name;
  final double price;
  final int quantity;

  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory CartItem.fromDoc(String id, Map<String, dynamic> data) {
    return CartItem(
      id: id,
      name: (data['name'] ?? '').toString(),
      price: (data['price'] is int)
          ? (data['price'] as int).toDouble()
          : (data['price'] ?? 0.0) as double,
      quantity: (data['quantity'] ?? 1) is int
          ? (data['quantity'] ?? 1) as int
          : int.parse((data['quantity'] ?? 1).toString()),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'price': price,
        'quantity': quantity,
      };
}
