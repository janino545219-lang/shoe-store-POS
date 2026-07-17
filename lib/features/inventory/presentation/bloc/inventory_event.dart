import 'package:equatable/equatable.dart';
import '../../models/inventory_model.dart';

abstract class InventoryEvent extends Equatable {
  const InventoryEvent();
  @override
  List<Object?> get props => [];
}

class WatchInventory extends InventoryEvent {
  const WatchInventory();
}

class LoadInventoryLogs extends InventoryEvent {
  final String? productId;
  const LoadInventoryLogs({this.productId});
  @override
  List<Object?> get props => [productId];
}

class RecordStockMovement extends InventoryEvent {
  final String productId;
  final String productName;
  final MovementType type;
  final int quantity;
  final String? note;
  const RecordStockMovement({
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    this.note,
  });
  @override
  List<Object?> get props => [productId, type, quantity];
}

class InventoryItemsUpdated extends InventoryEvent {
  final List<InventoryItem> items;
  const InventoryItemsUpdated(this.items);
  @override
  List<Object?> get props => [items];
}

class InventoryLogsLoaded extends InventoryEvent {
  final List<StockMovement> logs;
  const InventoryLogsLoaded(this.logs);
  @override
  List<Object?> get props => [logs];
}

class InventoryStreamFailed extends InventoryEvent {
  final String message;
  const InventoryStreamFailed(this.message);
  @override
  List<Object?> get props => [message];
}
