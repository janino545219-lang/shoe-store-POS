enum MovementType { stockIn, stockOut }

enum StockStatus { inStock, lowStock, outOfStock }

class InventoryItem {
  final String productId;
  final String productName;
  final String category;
  final int currentStock;
  final int minimumStock;
  final String? imageUrl;

  const InventoryItem({
    required this.productId,
    required this.productName,
    required this.category,
    required this.currentStock,
    required this.minimumStock,
    this.imageUrl,
  });

  StockStatus get status {
    if (currentStock == 0) return StockStatus.outOfStock;
    if (currentStock < minimumStock) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  double get stockPercentage =>
      minimumStock > 0 ? (currentStock / (minimumStock * 3)).clamp(0.0, 1.0) : 1.0;
}

class StockMovement {
  final String id;
  final String productId;
  final String productName;
  final MovementType type;
  final int quantity;
  final String reason;
  final DateTime date;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.reason,
    required this.date,
  });
}
