import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:inventory_flow/core/errors/failure.dart';
import 'package:inventory_flow/core/logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRepository {
  // ===== NEW AUTH FLOW =====
  Future<Either<Failure, void>> sendOTP({required String email});
  Future<Either<Failure, void>> verifyOTP(
      {required String email, required String otp});
  Future<Either<Failure, void>> signout();
  Future<Either<Failure, void>> deleteAccount({required String userId});
}

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient supabaseClient;
  AuthRepositoryImpl({required this.supabaseClient});

  @override
  Future<Either<Failure, void>> verifyOTP(
      {required String email, required String otp}) async {
    try {
      await supabaseClient.auth.verifyOTP(
        type: OtpType.email,
        email: email,
        token: otp,
      );
      return right(null);
    } catch (e) {
      Logger.log("AuthRepositoryImpl[verifyOTP()] Error: ${e.toString()}");
      if (e is AuthException) {
        if (e is AuthRetryableFetchException) {
          return left(
              Failure(message: "Connection timed out or Failed host lookup"));
        }
        return left(Failure(message: e.message));
      } else {
        return left(Failure(message: "An unknown error occurred"));
      }
    }
  }

  @override
  Future<Either<Failure, void>> sendOTP({required String email}) async {
    try {
      await supabaseClient.auth.signInWithOtp(email: email);
      return right(null);
    } catch (e) {
      Logger.log("AuthRepositoryImpl[verifyOTP()] Error: ${e.toString()}");
      if (e is AuthException) {
        if (e is AuthRetryableFetchException) {
          return left(
              Failure(message: "Connection timed out or Failed host lookup"));
        }
        return left(Failure(message: e.message));
      } else if (e is SocketException) {
        return left(Failure(message: "Connection Error: ${e.message}"));
      } else {
        return left(Failure(message: "An unknown error occurred"));
      }
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount({required String userId}) async {
    try {
      await supabaseClient.functions.invoke('delete-user', body: {
        "user_id": userId,
      });

      await supabaseClient.auth.signOut();

      return right(null);
    } catch (e) {
      Logger.log("AuthRepositoryImpl[deleteAccount()] Error: ${e.toString()}");
      if (e is AuthException) {
        if (e is AuthRetryableFetchException) {
          return left(
              Failure(message: "Connection timed out or Failed host lookup"));
        }
        return left(Failure(message: e.message));
      } else {
        return left(Failure(message: "An unknown error occurred"));
      }
    }
  }

  @override
  Future<Either<Failure, void>> signout() async {
    try {
      await supabaseClient.auth.signOut();
      return right(null);
    } catch (e) {
      return left(Failure());
    }
  }

}
