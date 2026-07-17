import '../models/inventory_model.dart';

class InventoryDummyData {
  static final List<InventoryItem> items = [
    const InventoryItem(productId: 'prod-001', productName: 'Americano', category: 'Coffee', currentStock: 50, minimumStock: 15),
    const InventoryItem(productId: 'prod-002', productName: 'Latte', category: 'Coffee', currentStock: 35, minimumStock: 15),
    const InventoryItem(productId: 'prod-003', productName: 'Cappuccino', category: 'Coffee', currentStock: 28, minimumStock: 15),
    const InventoryItem(productId: 'prod-004', productName: 'Mocha', category: 'Coffee', currentStock: 22, minimumStock: 15),
    const InventoryItem(productId: 'prod-005', productName: 'Espresso', category: 'Coffee', currentStock: 45, minimumStock: 15),
    const InventoryItem(productId: 'prod-006', productName: 'Caramel Macchiato', category: 'Coffee', currentStock: 8, minimumStock: 10),
    const InventoryItem(productId: 'prod-007', productName: 'Matcha Latte', category: 'Non-Coffee', currentStock: 5, minimumStock: 10),
    const InventoryItem(productId: 'prod-008', productName: 'Chocolate Cake', category: 'Desserts', currentStock: 12, minimumStock: 5),
    const InventoryItem(productId: 'prod-009', productName: 'Blueberry Muffin', category: 'Pastries', currentStock: 0, minimumStock: 5),
    const InventoryItem(productId: 'prod-010', productName: 'Croissant', category: 'Pastries', currentStock: 20, minimumStock: 10),
  ];

  static final List<StockMovement> movements = [
    StockMovement(
      id: 'mov-001', productId: 'prod-001', productName: 'Americano',
      type: MovementType.stockIn, quantity: 20, reason: 'Restocked from supplier',
      date: DateTime(2026, 6, 18, 9, 0),
    ),
    StockMovement(
      id: 'mov-002', productId: 'prod-007', productName: 'Matcha Latte',
      type: MovementType.stockOut, quantity: 5, reason: 'Sales deduction',
      date: DateTime(2026, 6, 18, 11, 30),
    ),
    StockMovement(
      id: 'mov-003', productId: 'prod-006', productName: 'Caramel Macchiato',
      type: MovementType.stockOut, quantity: 7, reason: 'Sales deduction',
      date: DateTime(2026, 6, 19, 8, 45),
    ),
    StockMovement(
      id: 'mov-004', productId: 'prod-009', productName: 'Blueberry Muffin',
      type: MovementType.stockOut, quantity: 5, reason: 'Expired — disposed',
      date: DateTime(2026, 6, 19, 10, 0),
    ),
    StockMovement(
      id: 'mov-005', productId: 'prod-003', productName: 'Cappuccino',
      type: MovementType.stockIn, quantity: 10, reason: 'Restocked from supplier',
      date: DateTime(2026, 6, 20, 8, 0),
    ),
    StockMovement(
      id: 'mov-006', productId: 'prod-002', productName: 'Latte',
      type: MovementType.stockOut, quantity: 3, reason: 'Sales deduction',
      date: DateTime(2026, 6, 20, 9, 15),
    ),
  ];

  static List<InventoryItem> getLowStock() =>
      items.where((i) => i.status == StockStatus.lowStock).toList();

  static List<InventoryItem> getOutOfStock() =>
      items.where((i) => i.status == StockStatus.outOfStock).toList();

  static int get totalInStock =>
      items.where((i) => i.status == StockStatus.inStock).length;

  static int get totalLowStock =>
      items.where((i) => i.status == StockStatus.lowStock).length;

  static int get totalOutOfStock =>
      items.where((i) => i.status == StockStatus.outOfStock).length;
}
