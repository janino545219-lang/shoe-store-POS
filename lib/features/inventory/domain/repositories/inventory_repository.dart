import '../../models/inventory_model.dart';

abstract class InventoryRepository {
  Stream<List<InventoryItem>> watchInventory();
  Future<List<StockMovement>> getLogs({String? productId, int limit = 50});
  Future<void> recordMovement({
    required String productId,
    required String productName,
    required MovementType type,
    required int quantity,
    required String reason,
    required String staffId,
    required String staffName,
  });
}
