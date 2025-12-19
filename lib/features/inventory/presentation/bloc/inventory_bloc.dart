import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/model/inventory_model.dart';
import '../../data/repository/inventory_repository.dart';

part 'inventory_event.dart';
part 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final InventoryRepository inventoryRepository;

  InventoryBloc({required this.inventoryRepository})
      : super(InventoryInitial()) {
    on<LoadInventoryItems>(_onLoadInventory);
    on<UpdateStockLevel>(_onUpdateStockLevel);
  }

  Future<void> _onLoadInventory(
      LoadInventoryItems event, Emitter<InventoryState> emit) async {
    emit(InventoryLoading());

    final result = await inventoryRepository.getInventoryItems(
      customerId: event.customerId,
    );

    result.fold(
      (failure) => emit(InventoryError(message: failure.message)),
      (items) => emit(InventoryLoaded(inventoryItems: items)),
    );
  }

  Future<void> _onUpdateStockLevel(
    UpdateStockLevel event,
    Emitter<InventoryState> emit,
  ) async {
    emit(InventoryLoading());

    final result = await inventoryRepository.updateStockLevel(
      stockId: event.stockId,
      stockLevel: event.stockLevel,
    );

    result.fold(
      (failure) => emit(InventoryError(message: failure.message)),
      (_) => emit(StockLevelUpdated()),
    );
  }
}
