class CreateOrderModel {
  final String productId;
  final String customerId;
  final String vendorId;
  final int orderQuantity;
  final String status;
  final DateTime updatedAt;

  CreateOrderModel({
    required this.productId,
    required this.customerId,
    required this.vendorId,
    required this.orderQuantity,
    required this.status,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'product_id': productId,
      'customer_id': customerId,
      'vendor_id': vendorId,
      'order_quantity': orderQuantity,
      'status': status,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
