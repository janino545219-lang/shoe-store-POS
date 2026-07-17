import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../models/inventory_model.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

export 'inventory_event.dart';
export 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final InventoryRepository _repo;
  StreamSubscription<List<InventoryItem>>? _inventorySub;

  InventoryBloc(this._repo) : super(const InventoryInitial()) {
    on<WatchInventory>(_onWatch);
    on<LoadInventoryLogs>(_onLoadLogs);
    on<RecordStockMovement>(_onRecord);
    on<InventoryItemsUpdated>(_onItemsUpdated);
    on<InventoryLogsLoaded>(_onLogsLoaded);
    on<InventoryStreamFailed>((event, emit) => emit(InventoryError(event.message)));
  }

  Future<void> _onWatch(WatchInventory event, Emitter<InventoryState> emit) async {
    emit(const InventoryLoading());
    await _inventorySub?.cancel();
    _inventorySub = _repo.watchInventory().listen(
      (items) => add(InventoryItemsUpdated(items)),
      onError: (e) => add(InventoryStreamFailed(e.toString())),
    );
  }

  Future<void> _onLoadLogs(LoadInventoryLogs event, Emitter<InventoryState> emit) async {
    try {
      final logs = await _repo.getLogs(productId: event.productId);
      add(InventoryLogsLoaded(logs));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  Future<void> _onRecord(RecordStockMovement event, Emitter<InventoryState> emit) async {
    emit(const InventoryOperationLoading());
    try {
      await _repo.recordMovement(
        productId: event.productId,
        productName: event.productName,
        type: event.type,
        quantity: event.quantity,
        reason: event.note ?? '',
        staffId: '',
        staffName: '',
      );
      emit(const InventoryOperationSuccess('Stock updated successfully'));
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  void _onItemsUpdated(InventoryItemsUpdated event, Emitter<InventoryState> emit) {
    final current = state is InventoryLoaded ? state as InventoryLoaded : null;
    emit(InventoryLoaded(
      items: event.items,
      logs: current?.logs ?? [],
    ));
  }

  void _onLogsLoaded(InventoryLogsLoaded event, Emitter<InventoryState> emit) {
    final current = state is InventoryLoaded ? state as InventoryLoaded : null;
    emit(InventoryLoaded(
      items: current?.items ?? [],
      logs: event.logs,
    ));
  }

  @override
  Future<void> close() {
    _inventorySub?.cancel();
    return super.close();
  }
}
