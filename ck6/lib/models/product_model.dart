
class Product {
  int? id;
  String name;
  double price;
  int quantity;
  String description;
  int categoryId;
  String createdAt;
  Product({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.description,
    required this.categoryId,
    required this.createdAt,
  });
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'price': price,
      'quantity': quantity,
      'description': description,
      'category_id': categoryId,
      'created_at': createdAt,
    };
    if (id != null) map['id'] = id;
    return map;
  }
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      quantity: map['quantity'],
      description: map['description'] ?? '',
      categoryId: map['category_id'],
      createdAt: map['created_at'] ?? '',
    );
  }
}

