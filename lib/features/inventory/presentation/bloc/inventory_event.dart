part of 'inventory_bloc.dart';

// inventory_event.dart
abstract class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadInventoryItems extends InventoryEvent {
  final String customerId;

  const LoadInventoryItems({required this.customerId});
}

class UpdateStockLevel extends InventoryEvent {
  final String stockId;
  final int stockLevel;
  const UpdateStockLevel({
    required this.stockId,
    required this.stockLevel,
  });
}

class RefreshInventory extends InventoryEvent {}
