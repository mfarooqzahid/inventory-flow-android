import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/features/orders/data/model/detail_order.dart';

import '../../data/model/create_order.dart';
import '../../data/model/order_list_item.dart';
import '../../data/repository/order_repository.dart';

part 'order_event.dart';
part 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository;

  OrderBloc({required this.orderRepository}) : super(OrderInitial()) {
    on<PlaceOrderEvent>(_onPlaceOrder);
    on<GetOrderDetailEvent>(_onGetOrderDetailEvent);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatus);

    // retrive order list
    on<GetVendorCompletedOrdersEvent>(_onGetVendorCompletedOrders);
    on<GetVendorPendingOrdersEvent>(_onGetVendorPendingOrders);
    on<GetCustomerPendingOrdersEvent>(_onGetCustomerPendingOrders);


    // Get Order counts
    on<GetVendorPendingOrdersCountEvent>(_onGetVendorPendingOrdersCount);
    on<GetCustomerPendingOrdersCountEvent>(_onGetCustomerPendingOrdersCount);
    on<GetVendorCompletedOrdersCountEvent>(_onGetVendorCompletedOrdersCountEvent);
  }

  void _onPlaceOrder(PlaceOrderEvent event, Emitter<OrderState> emit) async {
    emit(OrderLoading());

    final result = await orderRepository.placeAnOrder(order: event.order);

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (_) => emit(OrderPlaced()),
    );
  }

  void _onGetCustomerPendingOrders(
    GetCustomerPendingOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());

    final result = await orderRepository.getCustomerPendingOrders(
      customerId: event.customerId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (pendingOrders) => emit(OrdersListLoaded(orders: pendingOrders)),
    );
  }

  void _onGetVendorPendingOrders(
    GetVendorPendingOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());

    final result = await orderRepository.getVendorPendingOrders(
      vendorId: event.vendorId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (pendingOrders) => emit(OrdersListLoaded(orders: pendingOrders)),
    );
  }

  void _onGetVendorPendingOrdersCount(
    GetVendorPendingOrdersCountEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());

    final result = await orderRepository.getVendorPendingOrdersCount(
      vendorId: event.vendorId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (count) => emit(OrdersCountLoaded(count: count)),
    );
  }

  void _onGetVendorCompletedOrders(
    GetVendorCompletedOrdersEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());

    final result = await orderRepository.getVendorCompletedOrders(
      vendorId: event.vendorId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (orders) => emit(OrdersListLoaded(orders: orders)),
    );
  }

  void _onUpdateOrderStatus(
    UpdateOrderStatusEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());

    final result = await orderRepository.updateOrderStatus(
      orderId: event.orderId,
      newStatus: event.newStatus,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (_) => emit(OrderStatusUpdated()),
    );
  }

  Future<void> _onGetOrderDetailEvent(
      GetOrderDetailEvent event, Emitter<OrderState> emit) async {
    emit(OrderLoading());

    final result = await orderRepository.getOrderDetails(
      orderId: event.orderId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (order) => emit(OrderDetailsLoaded(order: order)),
    );
  }

  Future<void> _onGetCustomerPendingOrdersCount(
      GetCustomerPendingOrdersCountEvent event,
      Emitter<OrderState> emit) async {
    emit(OrderLoading());

    final result = await orderRepository.getCustomerPendingOrdersCount(
      customerId: event.customerId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (count) => emit(OrdersCountLoaded(count: count)),
    );
  }

  Future<void> _onGetVendorCompletedOrdersCountEvent(GetVendorCompletedOrdersCountEvent event, Emitter<OrderState> emit) async {

    emit(OrderLoading());

    final result = await orderRepository.getVendorCompletedOrdersCount(
      vendorId: event.vendorId,
    );

    result.fold(
      (failure) => emit(OrderError(message: failure.message)),
      (count) => emit(OrdersCountLoaded(count: count)),
    );
  }
}
