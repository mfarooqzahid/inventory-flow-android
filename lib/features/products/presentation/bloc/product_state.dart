part of 'product_bloc.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;

  const ProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class ProductCountLoaded extends ProductState {
  final int count;

  const ProductCountLoaded(this.count);

  @override
  List<Object?> get props => [count];
}

class ProductAdded extends ProductState {}

class ProductUpdated extends ProductState {}

class ProductError extends ProductState {
  final String message;

  const ProductError(this.message);

  @override
  List<Object?> get props => [message];
}

final class ProductDetailLoaded extends ProductState {
  final ProductModel product;

  const ProductDetailLoaded({required this.product});
}
