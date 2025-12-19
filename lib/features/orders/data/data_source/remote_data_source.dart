import 'dart:io';

import 'package:inventory_flow/core/logger/logger.dart';
import 'package:inventory_flow/features/orders/data/model/create_order.dart';
import 'package:inventory_flow/features/orders/data/model/detail_order.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/order_list_item.dart';

abstract class OrderRemoteDataSource {
  Future<void> orderStock({required CreateOrderModel order});

  Future<List<OrderListItemModel>> getCustomerPendingOrders({
    required String customerId,
  });

  Future<List<OrderListItemModel>> getVendorPendingOrders(
      {required String vendorId});

  Future<List<OrderListItemModel>> getVendorCompletedOrders(
      {required String vendorId});

  Future<int> getVendorPendingOrdersCount({required String vendorId});
  Future<int> getCustomerPendingOrdersCount({required String customerId});
  Future<int> getVendorCompletedOrdersCount({required String vendorId});

  Future<void> updateOrderStatus({
    required String orderId,
    required String newStatus,
  });

  Future<OrderDetailModel> getOrderDetails({required String orderId});
}

class OrderRemoteDataSourceImpl extends OrderRemoteDataSource {
  final SupabaseClient supabaseClient;
  static const String _ordersTable = 'orders';

  OrderRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<void> orderStock({required CreateOrderModel order}) async {
    try {
      await supabaseClient.from(_ordersTable).insert(order.toMap());
    } catch (e) {
      Logger.log("OrderRemoteDataSourceImpl -> placeAnOrder : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "We couldn't place your order at the moment. Please try again.");
    }
  }

  @override
  Future<List<OrderListItemModel>> getCustomerPendingOrders({
    required String customerId,
  }) async {
    try {
      final response = await supabaseClient
          .from(_ordersTable)
          .select(
            """
                id,
                status,
                order_quantity,
                products(
                name,
                photo_url,
                sku,
                in_stock
                )
              """,
          )
          .eq('customer_id', customerId)
          .neq('status', "completed")
          .order('created_at', ascending: false);

      return response
          .map<OrderListItemModel>((json) => OrderListItemModel.fromMap(json))
          .toList();
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getCustomerPendingOrders : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "Unable to load your pending orders. Please try again later.");
    }
  }

  @override
  Future<List<OrderListItemModel>> getVendorPendingOrders({
    required String vendorId,
  }) async {
    try {
      final response = await supabaseClient
          .from(_ordersTable)
          .select(
            """
                id,
                status,
                order_quantity,
                products(
                name,
                photo_url,
                sku,
                in_stock
                )
              """,
          )
          .eq('vendor_id', vendorId)
          .neq('status', 'completed')
          .order('created_at', ascending: false);

      return response.map<OrderListItemModel>((json) {
        return OrderListItemModel.fromMap(json);
      }).toList();
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getVendorPendingOrders : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      if (e is SocketException) {
        throw FormatException(e.message);
      }
      throw FormatException('Unable to fetch pending orders for this vendor.');
    }
  }

  @override
  Future<int> getVendorPendingOrdersCount({required String vendorId}) async {
    try {
      final count = await supabaseClient
          .from(_ordersTable)
          .count()
          .eq('vendor_id', vendorId)
          .inFilter('status', ['pending', 'processing', 'shipped']);

      return count;
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getVendorPendingOrdersCount : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException('Could not retrieve the count of pending orders.');
    }
  }

  @override
  Future<List<OrderListItemModel>> getVendorCompletedOrders({
    required String vendorId,
  }) async {
    try {
      final response = await supabaseClient
          .from(_ordersTable)
          .select(
            """
                id,
                status,
                order_quantity,
                products(
                name,
                photo_url,
                sku,
                in_stock
                )
              """,
          )
          .eq('vendor_id', vendorId)
          .eq('status', 'completed')
          .order('updated_at', ascending: false);

      return response
          .map<OrderListItemModel>((json) => OrderListItemModel.fromMap(json))
          .toList();
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getVendorCompletedOrders : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          'Unable to load completed orders. Please try again later.');
    }
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required String newStatus,
  }) async {
    try {
      await supabaseClient.from(_ordersTable).update({
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> updateOrderStatus : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          'Failed to update the order status. Please try again.');
    }
  }

  @override
  Future<OrderDetailModel> getOrderDetails({required String orderId}) async {
    try {
      final response = await supabaseClient.from(_ordersTable).select("""
                id,
                order_quantity,
                status,
                created_at,
                updated_at,
                products(*),
                customers(
                users(*))
                """).eq('id', orderId).single();

      Logger.log(response.toString());
      return OrderDetailModel.fromMap(response);
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getOrderDetails : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      if (e is SocketException) {
        throw FormatException(e.message);
      }
      throw FormatException(
          "Couldn't load order details. Please check the order and try again.");
    }
  }

  @override
  Future<int> getCustomerPendingOrdersCount(
      {required String customerId}) async {
    try {
      final count = await supabaseClient
          .from(_ordersTable)
          .count()
          .eq('customer_id', customerId)
          .inFilter('status', ['pending', 'processing', 'shipped']);

      return count;
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getVendorPendingOrdersCount : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException('Could not retrieve the count of pending orders.');
    }
  }

  @override
  Future<int> getVendorCompletedOrdersCount({required String vendorId}) async {
    try {
      final count = await supabaseClient
          .from(_ordersTable)
          .count()
          .eq('vendor_id', vendorId)
          .eq('status', "completed");

      return count;
    } catch (e) {
      Logger.log(
          "OrderRemoteDataSourceImpl -> getVendorPendingOrdersCount : ${e.toString()}");
      if (e is PostgrestException) {
        throw FormatException(e.message);
      }
      throw FormatException('Could not retrieve the count of pending orders.');
    }
  }
}
