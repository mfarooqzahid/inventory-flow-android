// inventory_state.dart
part of 'inventory_bloc.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class InventoryLoaded extends InventoryState {
  final List<InventoryItem> inventoryItems;

  const InventoryLoaded({required this.inventoryItems});

  @override
  List<Object?> get props => [inventoryItems];
}

class StockLevelUpdated extends InventoryState {}

class InventoryError extends InventoryState {
  final String message;

  const InventoryError({required this.message});

  @override
  List<Object?> get props => [message];
}
