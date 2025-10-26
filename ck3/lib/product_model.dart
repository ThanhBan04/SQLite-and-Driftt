class Product {
  final int? id;
  final String name;
  final double price;
  final int quantity;
  final String description;
  final String createdAt;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'description': description,
      'created_at': createdAt,
    };
  }
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      quantity: map['quantity'],
      description: map['description'] ?? '',
      createdAt: map['created_at'] ?? '',
    );
  }
}

