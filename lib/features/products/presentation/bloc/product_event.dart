part of 'product_bloc.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class LoadVendorProducts extends ProductEvent {
  final String vendorId;

  const LoadVendorProducts({required this.vendorId});

  @override
  List<Object?> get props => [vendorId];
}

class GetProductCount extends ProductEvent {
  final String vendorId;

  const GetProductCount(this.vendorId);

  @override
  List<Object?> get props => [vendorId];
}

class AddProductEvent extends ProductEvent {
  final String vendorId;
  final File imageFile;
  final String name;
  final String sku;
  final bool inStock;
  final double price;
  final String description;

  const AddProductEvent({
    required this.vendorId,
    required this.imageFile,
    required this.name,
    required this.sku,
    required this.inStock,
    required this.price,
    required this.description,
  });
}

class UpdateProductEvent extends ProductEvent {
  final String id;
  final String vendorId;
  final File? imageFile;
  final String imageUrl;
  final String name;
  final String sku;
  final bool inStock;
  final double price;
  final String description;

  const UpdateProductEvent({
    required this.id,
    required this.vendorId,
    required this.imageFile,
    required this.imageUrl,
    required this.name,
    required this.sku,
    required this.inStock,
    required this.price,
    required this.description,
  });
}

final class GetProductDetails extends ProductEvent {
  final String productId;

  const GetProductDetails({required this.productId});
}
