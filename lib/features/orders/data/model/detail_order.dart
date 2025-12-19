import 'package:inventory_flow/features/products/products.dart';
import 'package:inventory_flow/features/profile/profile.dart';

class OrderDetailModel {
  final String id;
  final int orderQuantity;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserModel customer;
  final ProductModel product;

  const OrderDetailModel({
    required this.id,
    required this.orderQuantity,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.customer,
    required this.product,
  });

  factory OrderDetailModel.fromMap(Map<String, dynamic> map) {
    return OrderDetailModel(
      id: map['id'],
      orderQuantity: map['order_quantity'],
      status: map['status'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      customer: UserModel.fromMap(map['customers']['users']),
      product: ProductModel.fromMap(map['products']),
    );
  }

  @override
  String toString() {
    return 'OrderDetailModel(id: $id, orderQuantity: $orderQuantity, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, customer: $customer, product: $product)';
  }
}
