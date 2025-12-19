import 'package:inventory_flow/features/products/products.dart';

class InventoryItem {
  final String id;
  final String productId;
  final int stockLevel;
  final DateTime lastUpdate;
  final ProductModel product;

  InventoryItem({
    required this.id,
    required this.productId,
    required this.stockLevel,
    required this.lastUpdate,
    required this.product,
  });

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map["id"],
      productId: map['product_id'],
      stockLevel: map['stock_level'],
      lastUpdate: DateTime.parse(map['updated_at']),
      product: ProductModel.fromMap(map['products']),
    );
  }
}
