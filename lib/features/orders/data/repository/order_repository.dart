import 'package:dartz/dartz.dart';

import 'package:inventory_flow/core/errors/failure.dart';
import 'package:inventory_flow/features/orders/data/model/detail_order.dart';

import '../data_source/remote_data_source.dart';
import '../model/create_order.dart';
import '../model/order_list_item.dart';

abstract class OrderRepository {
  Future<Either<Failure, void>> placeAnOrder({required CreateOrderModel order});

  Future<Either<Failure, List<OrderListItemModel>>> getCustomerPendingOrders({
    required String customerId,
  });

  Future<Either<Failure, List<OrderListItemModel>>> getVendorPendingOrders({
    required String vendorId,
  });

    Future<Either<Failure, List<OrderListItemModel>>> getVendorCompletedOrders({
    required String vendorId,
  });

  Future<Either<Failure, int>> getVendorPendingOrdersCount({
    required String vendorId,
  });

  Future<Either<Failure, int>> getCustomerPendingOrdersCount({
    required String customerId,
  });

  Future<Either<Failure, int>> getVendorCompletedOrdersCount({
    required String vendorId,
  });



  Future<Either<Failure, void>> updateOrderStatus({
    required String orderId,
    required String newStatus,
  });

  Future<Either<Failure, OrderDetailModel>> getOrderDetails(
      {required String orderId});
}

class OrderRepositoryImpl extends OrderRepository {
  final OrderRemoteDataSource remoteDataSource;

  OrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, void>> placeAnOrder({
    required CreateOrderModel order,
  }) async {
    try {
      await remoteDataSource.orderStock(order: order);
      return right(null);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<OrderListItemModel>>> getCustomerPendingOrders({
    required String customerId,
  }) async {
    try {
      final orders = await remoteDataSource.getCustomerPendingOrders(
        customerId: customerId,
      );
      return right(orders);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<OrderListItemModel>>> getVendorPendingOrders({
    required String vendorId,
  }) async {
    try {
      final orders = await remoteDataSource.getVendorPendingOrders(
        vendorId: vendorId,
      );
      return right(orders);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, int>> getVendorPendingOrdersCount({
    required String vendorId,
  }) async {
    try {
      final count = await remoteDataSource.getVendorPendingOrdersCount(
        vendorId: vendorId,
      );
      return right(count);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }
  @override
  Future<Either<Failure, int>> getCustomerPendingOrdersCount({
    required String customerId,
  }) async {
    try {
      final count = await remoteDataSource.getCustomerPendingOrdersCount(
        customerId: customerId,
      );
      return right(count);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<OrderListItemModel>>> getVendorCompletedOrders({
    required String vendorId,
  }) async {
    try {
      final orders = await remoteDataSource.getVendorCompletedOrders(
        vendorId: vendorId,
      );
      return right(orders);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateOrderStatus({
    required String orderId,
    required String newStatus,
  }) async {
    try {
      await remoteDataSource.updateOrderStatus(
        orderId: orderId,
        newStatus: newStatus,
      );
      return right(null);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, OrderDetailModel>> getOrderDetails(
      {required String orderId}) async {
    try {
      final response = await remoteDataSource.getOrderDetails(orderId: orderId);
      return right(response);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }
  
  @override
  Future<Either<Failure, int>> getVendorCompletedOrdersCount({required String vendorId}) async {
    try {
      final count = await remoteDataSource.getVendorCompletedOrdersCount(
        vendorId: vendorId,
      );
      return right(count);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }
}
