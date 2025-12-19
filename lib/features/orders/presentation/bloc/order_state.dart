part of 'order_bloc.dart';

abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderPlaced extends OrderState {}

class OrderStatusUpdated extends OrderState {}

class OrderDetailsLoaded extends OrderState {
  final OrderDetailModel order;

  const OrderDetailsLoaded({required this.order});

  @override
  List<Object> get props => [order];
}

class OrdersListLoaded extends OrderState {
  final List<OrderListItemModel> orders;
  const OrdersListLoaded({required this.orders});

  @override
  List<Object> get props => [orders];
}

class OrdersCountLoaded extends OrderState {
  final int count;

  const OrdersCountLoaded({required this.count});

  @override
  List<Object> get props => [count];
}

class OrderError extends OrderState {
  final String message;

  const OrderError({required this.message});

  @override
  List<Object> get props => [message];
}
