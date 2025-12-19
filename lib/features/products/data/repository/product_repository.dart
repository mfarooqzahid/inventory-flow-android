import 'package:dartz/dartz.dart';
import '/core/errors/failure.dart';
import '../models/product.dart';
import '../data_source/remote_data_source.dart';

abstract class ProductRepository {
  Future<Either<Failure, int>> getProductCount({required String vendorId});
  Future<Either<Failure, List<ProductModel>>> getVendorsProducts(
      {required String vendorId});
  Future<Either<Failure, void>> addProduct({required ProductModel product});
  Future<Either<Failure, void>> updateProduct({required ProductModel product});
  Future<Either<Failure, ProductModel>> getProductDetails(
      {required String productId});
}

class ProductRepositoryImpl extends ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, int>> getProductCount(
      {required String vendorId}) async {
    try {
      final count = await remoteDataSource.getProductCount(vendorId: vendorId);
      return Right(count);
    } on FormatException catch (e) {
      return Left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<ProductModel>>> getVendorsProducts(
      {required String vendorId}) async {
    try {
      final products =
          await remoteDataSource.getVendorsProducts(vendorId: vendorId);
      return Right(products);
    } on FormatException catch (e) {
      return Left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> addProduct(
      {required ProductModel product}) async {
    try {
      await remoteDataSource.addProduct(product: product);
      return const Right(null);
    } on FormatException catch (e) {
      return Left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateProduct(
      {required ProductModel product}) async {
    try {
      await remoteDataSource.updateProduct(product: product);

      return right(null);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }


  @override
  Future<Either<Failure, ProductModel>> getProductDetails(
      {required String productId}) async {
    try {
      final product =
          await remoteDataSource.getProductDetail(productId: productId);
      return right(product);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }
}
