import '../models/product_model.dart';

class ProductDummyData {
  static final List<ProductModel> products = [
    ProductModel(
      id: 'prod-001',
      name: 'Americano',
      description: 'A smooth, bold espresso diluted with hot water. Rich in flavor with a clean finish.',
      price: 95,
      cost: 40,
      stock: 50,
      category: 'Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 10),
    ),
    ProductModel(
      id: 'prod-002',
      name: 'Latte',
      description: 'Creamy espresso blended with steamed milk and a light layer of microfoam.',
      price: 120,
      cost: 55,
      stock: 35,
      category: 'Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 10),
    ),
    ProductModel(
      id: 'prod-003',
      name: 'Cappuccino',
      description: 'Equal parts espresso, steamed milk, and thick milk foam for a classic Italian experience.',
      price: 115,
      cost: 52,
      stock: 28,
      category: 'Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 11),
    ),
    ProductModel(
      id: 'prod-004',
      name: 'Mocha',
      description: 'Espresso with chocolate syrup and steamed milk — a rich, indulgent treat.',
      price: 125,
      cost: 58,
      stock: 22,
      category: 'Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 11),
    ),
    ProductModel(
      id: 'prod-005',
      name: 'Espresso',
      description: 'Pure, concentrated coffee shot with a golden crema — the foundation of all great coffee.',
      price: 80,
      cost: 30,
      stock: 45,
      category: 'Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 12),
    ),
    ProductModel(
      id: 'prod-006',
      name: 'Caramel Macchiato',
      description: 'Vanilla-flavored drink with espresso, milk and a caramel drizzle on top.',
      price: 145,
      cost: 65,
      stock: 8,
      category: 'Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 12),
    ),
    ProductModel(
      id: 'prod-007',
      name: 'Matcha Latte',
      description: 'Premium Japanese matcha whisked with steamed milk for a smooth, earthy flavor.',
      price: 135,
      cost: 60,
      stock: 5,
      category: 'Non-Coffee',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 15),
    ),
    ProductModel(
      id: 'prod-008',
      name: 'Chocolate Cake',
      description: 'Rich, moist dark chocolate layer cake with a velvety ganache frosting.',
      price: 150,
      cost: 70,
      stock: 12,
      category: 'Desserts',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 15),
    ),
    ProductModel(
      id: 'prod-009',
      name: 'Blueberry Muffin',
      description: 'Freshly baked muffin bursting with plump blueberries and a golden crumble top.',
      price: 85,
      cost: 38,
      stock: 0,
      category: 'Pastries',
      status: ProductStatus.inactive,
      createdAt: DateTime(2026, 1, 20),
    ),
    ProductModel(
      id: 'prod-010',
      name: 'Croissant',
      description: 'Buttery, flaky French pastry with a perfectly golden, crispy exterior.',
      price: 75,
      cost: 32,
      stock: 20,
      category: 'Pastries',
      status: ProductStatus.active,
      createdAt: DateTime(2026, 1, 20),
    ),
  ];

  static List<ProductModel> getByCategory(String category) =>
      products.where((p) => p.category == category).toList();

  static List<ProductModel> getLowStock() =>
      products.where((p) => p.isLowStock).toList();

  static List<ProductModel> getOutOfStock() =>
      products.where((p) => p.isOutOfStock).toList();

  static List<ProductModel> search(String query) {
    final q = query.toLowerCase();
    return products
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  static ProductModel? findById(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
