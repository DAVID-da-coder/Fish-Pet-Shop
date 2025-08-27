/// Product model for Firestore `products` collection.
/// Document fields:
/// name:String, imageUrl:String, price:double, category:String
class Product {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.category,
  });

  factory Product.fromDoc(String id, Map<String, dynamic> data) {
    return Product(
      id: id,
      name: (data['name'] ?? '').toString(),
      imageUrl: (data['imageUrl'] ?? '').toString(),
      price: (data['price'] ?? 0).toDouble(),
      category: (data['category'] ?? 'Others').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
        'category': category,
      };
}
