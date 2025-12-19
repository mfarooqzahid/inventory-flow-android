class OrderListItemModel {
  final String id;
  final int orderQuantity;
  final String status;
  final String productName;
  final String productPhotoUrl;
  final String sku;
  final bool instock;

  const OrderListItemModel({
    required this.id,
    required this.orderQuantity,
    required this.status,
    required this.productName,
    required this.productPhotoUrl,
    required this.sku,
    required this.instock,
  });

  factory OrderListItemModel.fromMap(Map<String, dynamic> map) {
    return OrderListItemModel(
      id: map['id'],
      orderQuantity: map['order_quantity'],
      status: map['status'],
      productName: map['products']['name'],
      productPhotoUrl: map['products']['photo_url'],
      sku: map['products']['sku'],
      instock: map['products']['in_stock']
    );
  }
}
