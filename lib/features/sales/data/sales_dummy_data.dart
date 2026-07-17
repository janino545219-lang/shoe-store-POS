import '../models/sale_model.dart';

class SalesDummyData {
  static final List<SaleModel> sales = [
    SaleModel(
      id: 'sale-001',
      invoiceNumber: 'INV-2026-001',
      date: DateTime(2026, 6, 20, 9, 15),
      cashier: 'Maria Santos',
      items: const [
        SaleItem(productId: 'prod-001', productName: 'Americano', price: 95, quantity: 2),
        SaleItem(productId: 'prod-010', productName: 'Croissant', price: 75, quantity: 1),
      ],
      subtotal: 265,
      tax: 31.80,
      discount: 0,
      grandTotal: 296.80,
    ),
    SaleModel(
      id: 'sale-002',
      invoiceNumber: 'INV-2026-002',
      date: DateTime(2026, 6, 20, 10, 42),
      cashier: 'Juan Dela Cruz',
      items: const [
        SaleItem(productId: 'prod-002', productName: 'Latte', price: 120, quantity: 1),
        SaleItem(productId: 'prod-006', productName: 'Caramel Macchiato', price: 145, quantity: 1),
        SaleItem(productId: 'prod-008', productName: 'Chocolate Cake', price: 150, quantity: 1),
      ],
      subtotal: 415,
      tax: 49.80,
      discount: 20,
      grandTotal: 444.80,
    ),
    SaleModel(
      id: 'sale-003',
      invoiceNumber: 'INV-2026-003',
      date: DateTime(2026, 6, 20, 11, 5),
      cashier: 'Maria Santos',
      items: const [
        SaleItem(productId: 'prod-005', productName: 'Espresso', price: 80, quantity: 3),
        SaleItem(productId: 'prod-003', productName: 'Cappuccino', price: 115, quantity: 1),
      ],
      subtotal: 355,
      tax: 42.60,
      discount: 0,
      grandTotal: 397.60,
    ),
    SaleModel(
      id: 'sale-004',
      invoiceNumber: 'INV-2026-004',
      date: DateTime(2026, 6, 19, 14, 30),
      cashier: 'Ana Reyes',
      items: const [
        SaleItem(productId: 'prod-007', productName: 'Matcha Latte', price: 135, quantity: 2),
        SaleItem(productId: 'prod-010', productName: 'Croissant', price: 75, quantity: 2),
      ],
      subtotal: 420,
      tax: 50.40,
      discount: 0,
      grandTotal: 470.40,
    ),
    SaleModel(
      id: 'sale-005',
      invoiceNumber: 'INV-2026-005',
      date: DateTime(2026, 6, 19, 16, 10),
      cashier: 'Juan Dela Cruz',
      items: const [
        SaleItem(productId: 'prod-004', productName: 'Mocha', price: 125, quantity: 2),
        SaleItem(productId: 'prod-008', productName: 'Chocolate Cake', price: 150, quantity: 1),
      ],
      subtotal: 400,
      tax: 48.00,
      discount: 40,
      grandTotal: 408.00,
    ),
    SaleModel(
      id: 'sale-006',
      invoiceNumber: 'INV-2026-006',
      date: DateTime(2026, 6, 18, 8, 55),
      cashier: 'Ana Reyes',
      items: const [
        SaleItem(productId: 'prod-001', productName: 'Americano', price: 95, quantity: 1),
        SaleItem(productId: 'prod-002', productName: 'Latte', price: 120, quantity: 1),
        SaleItem(productId: 'prod-003', productName: 'Cappuccino', price: 115, quantity: 1),
        SaleItem(productId: 'prod-005', productName: 'Espresso', price: 80, quantity: 1),
      ],
      subtotal: 410,
      tax: 49.20,
      discount: 0,
      grandTotal: 459.20,
    ),
  ];

  static double get totalRevenue =>
      sales.fold(0, (sum, s) => sum + s.grandTotal);

  static SaleModel? findById(String id) {
    try {
      return sales.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<SaleModel> getByDate(DateTime date) {
    return sales
        .where((s) =>
            s.date.year == date.year &&
            s.date.month == date.month &&
            s.date.day == date.day)
        .toList();
  }
}
