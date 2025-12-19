import 'package:dartz/dartz.dart';
import 'package:inventory_flow/features/inventory/data/data_sources/remote_data_source.dart';

import '../../../../core/errors/failure.dart';
import '../model/inventory_model.dart';

abstract class InventoryRepository {
  Future<Either<Failure, List<InventoryItem>>> getInventoryItems({
    required String customerId,
  });
  
  Future<Either<Failure, void>> updateStockLevel({
    required String stockId,
    required int stockLevel,
  });
}

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource remoteDataSource;

  const InventoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<InventoryItem>>> getInventoryItems(
      {required String customerId}) async {
    try {
      final items =
          await remoteDataSource.getInventoryItems(customerId: customerId);
      return right(items);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateStockLevel({
    required String stockId,
    required int stockLevel,
  }) async {
    try {
      await remoteDataSource.updateStockLevel(
        stockId: stockId,
        stockLevel: stockLevel,
      );
      return right(null);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }
}
