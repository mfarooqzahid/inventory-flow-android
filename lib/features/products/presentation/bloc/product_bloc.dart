import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inventory_flow/core/storage_service/storage_services.dart';
import '../../data/repository/product_repository.dart';
import '../../data/models/product.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;
  final StorageServices storageServices;

  ProductBloc({
    required this.productRepository,
    required this.storageServices,
  }) : super(ProductInitial()) {
    on<LoadVendorProducts>(_onLoadVendorProducts);
    on<GetProductCount>(_onGetProductCount);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<GetProductDetails>(_onGetProductDetails);
  }

  Future<void> _onLoadVendorProducts(
    LoadVendorProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    final result =
        await productRepository.getVendorsProducts(vendorId: event.vendorId);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (products) => emit(ProductLoaded(products)),
    );
  }

  Future<void> _onGetProductCount(
    GetProductCount event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    final result =
        await productRepository.getProductCount(vendorId: event.vendorId);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (count) => emit(ProductCountLoaded(count)),
    );
  }

  Future<void> _onAddProduct(
    AddProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());

    final result = await storageServices.uploadFile(event.imageFile);

    await result.fold((failure) async => emit(ProductError(failure.message)),
        (photoUrl) async {
      final product = ProductModel(
        id: "",
        productName: event.name,
        sku: event.sku,
        inStock: event.inStock,
        vendorId: event.vendorId,
        photoUrl: photoUrl,
        productDescription: event.description,
        price: event.price,
      );

      final result = await productRepository.addProduct(product: product);
      result.fold(
        (failure) => emit(ProductError(failure.message)),
        (_) => emit(ProductAdded()),
      );
    });
  }

  Future<void> _onGetProductDetails(
      GetProductDetails event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    final result =
        await productRepository.getProductDetails(productId: event.productId);

    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (product) => emit(ProductDetailLoaded(product: product)),
    );
  }

  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());

    String? photoUrl = event.imageUrl;

    // If a new image is provided, upload it and use its URL
    if (event.imageFile != null) {
      final uploadResult = await storageServices.uploadFile(event.imageFile!);
      final uploadFolded = await uploadResult.fold(
        (failure) async {
          emit(ProductError(failure.message));
          return null;
        },
        (uploadedUrl) async => uploadedUrl,
      );
      if (uploadFolded == null) return;
      photoUrl = uploadFolded;
    }

    final product = ProductModel(
      id: event.id,
      productName: event.name,
      sku: event.sku,
      inStock: event.inStock,
      vendorId: event.vendorId,
      photoUrl: photoUrl ,
      productDescription: event.description,
      price: event.price,
    );

    final result = await productRepository.updateProduct(product: product);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (_) => emit(ProductUpdated()),
    );
  }
}
