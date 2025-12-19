part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

final class Signin extends AuthEvent {
  final String email;
  final String password;

  const Signin({required this.email, required this.password});
}

final class Signup extends AuthEvent {
  final String email;
  final String password;
  final String confirmPassword;

  const Signup({
    required this.email,
    required this.password,
    required this.confirmPassword,
  });
}

final class Signout extends AuthEvent {}

final class DeleteAccount extends AuthEvent {
  final String userId;

  const DeleteAccount({required this.userId});
}

final class ResetPassword extends AuthEvent {
  final String email;

  const ResetPassword({required this.email});
}


final class VerifyOtp extends AuthEvent {
  final String email;
  final String otp;

  const VerifyOtp({required this.email, required this.otp});
}
final class SendOtp extends AuthEvent {
  final String email;

  const SendOtp({required this.email});
}
