class Product {
  final String id;
  final String? userId;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final String category;
  final String unit;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    this.userId,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    required this.category,
    this.unit = 'pcs',
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      name: json['name'],
      description: json['description'],
      price: double.parse(json['price'].toString()),
      stock: int.parse(json['stock'].toString()),
      category: json['category'],
      unit: json['unit'] ?? 'pcs',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
      'unit': unit,
    };
  }

  Product copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    String? unit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
