import 'package:equatable/equatable.dart';
import '../../models/inventory_model.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();
  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {
  const InventoryInitial();
}

class InventoryLoading extends InventoryState {
  const InventoryLoading();
}

class InventoryLoaded extends InventoryState {
  final List<InventoryItem> items;
  final List<StockMovement> logs;
  const InventoryLoaded({required this.items, this.logs = const []});
  @override
  List<Object?> get props => [items, logs];

  InventoryLoaded copyWith({List<InventoryItem>? items, List<StockMovement>? logs}) {
    return InventoryLoaded(
      items: items ?? this.items,
      logs: logs ?? this.logs,
    );
  }
}

class InventoryOperationLoading extends InventoryState {
  const InventoryOperationLoading();
}

class InventoryOperationSuccess extends InventoryState {
  final String message;
  const InventoryOperationSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class InventoryError extends InventoryState {
  final String message;
  const InventoryError(this.message);
  @override
  List<Object?> get props => [message];
}
