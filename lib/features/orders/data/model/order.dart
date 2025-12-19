// class OrderModel {
//   final String id;
//   final String productId;
//   final String customerId;
//   final String vendorId;
//   final int orderQuantity;
//   final String status;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   const OrderModel({
//     required this.id,
//     required this.productId,
//     required this.customerId,
//     required this.vendorId,
//     required this.orderQuantity,
//     required this.status,
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   factory OrderModel.fromMap(Map<String, dynamic> map) {
//     return OrderModel(
//       id: map['id'],
//       productId: map['product_id'],
//       customerId: map['customer_id'],
//       vendorId: map['vendor_id'],
//       orderQuantity: map['order_quantity'],
//       status: map['status'],
//       createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
//       updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']),
//     );
//   }
// }
