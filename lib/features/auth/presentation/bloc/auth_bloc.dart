import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repository/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<SendOtp>(_onSendOtp);
    on<VerifyOtp>(_onVerifyOtp);
    on<Signout>(_onSignout);
    on<DeleteAccount>(_onDeleteAccount);
  }
  // ===== SIGN OUT =====

  Future<void> _onSignout(Signout event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await authRepository.signout();

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(AuthSuccess()),
    );
  }

  // ===== DELETE ACCOUNT =====

  Future<void> _onDeleteAccount(
      DeleteAccount event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await authRepository.deleteAccount(userId: event.userId);

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(AuthSuccess()),
    );
  }

  // ===== AUTH FLOW =====

  FutureOr<void> _onSendOtp(SendOtp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await authRepository.sendOTP(email: event.email);

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(AuthSuccess()),
    );
  }

  FutureOr<void> _onVerifyOtp(VerifyOtp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result =
        await authRepository.verifyOTP(email: event.email, otp: event.otp);

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(AuthSuccess()),
    );
  }
}
