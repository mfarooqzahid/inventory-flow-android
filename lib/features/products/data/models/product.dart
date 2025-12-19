class ProductModel {
  final String id;
  final String vendorId;
  final String productName;
  final String sku;
  final String productDescription;
  final bool inStock;
  final String photoUrl;
  final double price;
  ProductModel({
    required this.id,
    required this.productName,
    required this.sku,
    required this.inStock,
    required this.vendorId,
    required this.photoUrl,
    required this.productDescription,
    required this.price,
  });

  factory ProductModel.fromMap(Map<String, dynamic> doc) {
    return ProductModel(
      id: doc['id'],
      vendorId: doc['vendor_id'],
      productName: doc['name'],
      sku: doc['sku'],
      productDescription: doc['description'],
      inStock: doc['in_stock'] as bool,
      price: doc['price'] as double,
      photoUrl: doc['photo_url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': productName,
      'vendor_id': vendorId,
      'sku': sku,
      'description': productDescription,
      'in_stock': inStock,
      'price': price,
      'photo_url': photoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, \n productName: $productName, \n sku: $sku, \n productDescription: $productDescription, \n inStock: $inStock, \n photoUrl: $photoUrl, \n price: $price)';
  }
}
