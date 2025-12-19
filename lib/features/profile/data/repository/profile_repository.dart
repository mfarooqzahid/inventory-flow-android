import 'package:dartz/dartz.dart';
import 'package:inventory_flow/core/logger/logger.dart';
import '../data_sources/remote_data_sources.dart';
import '../model/user.dart';
import '/core/errors/failure.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserModel>> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  });
  Future<Either<Failure, UserModel?>> getUserProfile(String userId);

  Future<Either<Failure, void>> createUserProfile(UserModel userModel);
}

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSources remoteDataSources;
  const ProfileRepositoryImpl({required this.remoteDataSources});
  @override
  Future<Either<Failure, UserModel>> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final user =
          await remoteDataSources.updateUserProfile(data: data, userId: userId);
      return right(user);
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel?>> getUserProfile(String userId) async {
    try {
      final user = await remoteDataSources.getUserProfile(userId);
      return right(user);
    } catch (e) {
      Logger.log("[ProfileRepositoryImpl getProfile()] Error: $e");

      return left(Failure(
        message:
            "We are unable to fetch your profile at the moment. Please try again later.",
      ));
    }
  }

  @override
  Future<Either<Failure, void>> createUserProfile(UserModel userModel) async {
    try {
      await remoteDataSources.createUserProfile(userModel);

      return right(null);
    } catch (e) {
      return left(Failure(message: e.toString()));
    }
  }
}
