part of "order_bloc.dart";

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object> get props => [];
}

class PlaceOrderEvent extends OrderEvent {
  final CreateOrderModel order;

  const PlaceOrderEvent({required this.order});

  @override
  List<Object> get props => [order];
}

class GetCustomerPendingOrdersEvent extends OrderEvent {
  final String customerId;

  const GetCustomerPendingOrdersEvent({required this.customerId});
}

class GetCustomerPendingOrdersCountEvent extends OrderEvent {
  final String customerId;

  const GetCustomerPendingOrdersCountEvent({required this.customerId});

  @override
  List<Object> get props => [customerId];
}

class GetVendorPendingOrdersEvent extends OrderEvent {
  final String vendorId;

  const GetVendorPendingOrdersEvent({required this.vendorId});
}

class GetVendorPendingOrdersCountEvent extends OrderEvent {
  final String vendorId;

  const GetVendorPendingOrdersCountEvent({required this.vendorId});
}
class GetVendorCompletedOrdersCountEvent extends OrderEvent {
  final String vendorId;

  const GetVendorCompletedOrdersCountEvent({required this.vendorId});
}

class GetVendorCompletedOrdersEvent extends OrderEvent {
  final String vendorId;

  const GetVendorCompletedOrdersEvent({required this.vendorId});

  @override
  List<Object> get props => [vendorId];
}

class UpdateOrderStatusEvent extends OrderEvent {
  final String orderId;
  final String newStatus;

  const UpdateOrderStatusEvent({
    required this.orderId,
    required this.newStatus,
  });

  @override
  List<Object> get props => [orderId, newStatus];
}

class GetOrderDetailEvent extends OrderEvent {
  final String orderId;
  const GetOrderDetailEvent({required this.orderId});
}
