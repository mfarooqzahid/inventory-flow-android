import 'package:dartz/dartz.dart';
import 'package:inventory_flow/core/errors/failure.dart';
import '../model/customer.dart';
import '../data_sources/remote_data_source.dart';

abstract class CustomersRepository {
  Future<Either<Failure, List<Customer>>> getCustomers({
    required String vendorsId,
  });

  Future<Either<Failure, void>> updateCustomerStatus(
    String customerId,
    String newStatus,
  );

  Future<Either<Failure, String>> addNewCustomer({
    required String customerEmail,
    required String vendorId,
  });

  Future<Either<Failure, int>> getCustomerCount({
    required String vendorId,
  });

  Future<Either<Failure, int>> getPendingCustomerCount({
    required String vendorId,
  });

  Future<Either<Failure, void>> inviteCustomer({required String email, required String vendorId});
}

class CustomersRepositoryImpl implements CustomersRepository {
  final CustomersRemoteDataSource customersRemoteDataSource;

  const CustomersRepositoryImpl({required this.customersRemoteDataSource});

  @override
  Future<Either<Failure, List<Customer>>> getCustomers({
    required String vendorsId,
  }) async {
    try {
      final customers = await customersRemoteDataSource.getCustomers(
        vendorsId: vendorsId,
      );
      return right(customers);
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCustomerStatus(
    String customerId,
    String newStatus,
  ) async {
    try {
      await customersRemoteDataSource.updateCustomerStatus(
        customerId,
        newStatus,
      );
      return right(null);
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> addNewCustomer({
    required String customerEmail,
    required String vendorId,
  }) async {
    try {
      final result = await customersRemoteDataSource.addNewCustomer(
        customerEmail: customerEmail,
        vendorId: vendorId,
      );
      return right(result);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, int>> getCustomerCount({
    required String vendorId,
  }) async {
    try {
      final count = await customersRemoteDataSource.getCustomerCount(
        vendorId: vendorId,
      );
      return right(count);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, int>> getPendingCustomerCount({
    required String vendorId,
  }) async {
    try {
      final count =
          await customersRemoteDataSource.getPendingCustomerCount(
        vendorId: vendorId,
      );
      return right(count);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> inviteCustomer(
      {required String email, required String vendorId}) async {
    try {
      await customersRemoteDataSource.inviteCustomer(email: email, vendorId: vendorId);

      return right(null);
    } on FormatException catch (e) {
      return left(Failure(message: e.message));
    }
  }
}
