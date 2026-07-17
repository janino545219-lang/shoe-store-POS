import '../../domain/repositories/inventory_repository.dart';
import '../../models/inventory_model.dart';
import '../sources/inventory_remote_data_source.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource _source;
  InventoryRepositoryImpl(this._source);

  @override
  Stream<List<InventoryItem>> watchInventory() => _source.watchInventory();

  @override
  Future<List<StockMovement>> getLogs({String? productId, int limit = 50}) =>
      _source.getLogs(productId: productId, limit: limit);

  @override
  Future<void> recordMovement({
    required String productId,
    required String productName,
    required MovementType type,
    required int quantity,
    required String reason,
    required String staffId,
    required String staffName,
  }) =>
      _source.recordMovement(
        productId: productId,
        productName: productName,
        type: type,
        quantity: quantity,
        reason: reason,
        staffId: staffId,
        staffName: staffName,
      );
}
