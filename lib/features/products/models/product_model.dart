enum ProductStatus { active, inactive }

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double cost;
  final int stock;
  final String category;
  final String? imageUrl;
  final ProductStatus status;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.cost,
    required this.stock,
    required this.category,
    this.imageUrl,
    required this.status,
    required this.createdAt,
  });

  bool get isLowStock => stock > 0 && stock < 10;
  bool get isOutOfStock => stock == 0;
  double get profit => price - cost;
  double get profitMargin => price > 0 ? ((price - cost) / price) * 100 : 0;

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? cost,
    int? stock,
    String? category,
    String? imageUrl,
    ProductStatus? status,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      cost: (map['cost'] as num).toDouble(),
      stock: map['stock'] as int,
      category: map['category'] as String,
      imageUrl: map['imageUrl'] as String?,
      status: ProductStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => ProductStatus.active,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'cost': cost,
        'stock': stock,
        'category': category,
        'imageUrl': imageUrl,
        'status': status.name,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };
}
