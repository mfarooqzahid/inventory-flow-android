import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/config/validator/validator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/auth/presentation/bloc/auth_bloc.dart';
import '/core/config/assets/images.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailController = TextEditingController();
  bool isEmailValid = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateEmail);
  }

  void _validateEmail() {
    final isValidNow = emailRegex.hasMatch(emailController.text.trim());
    if (isValidNow != isEmailValid) {
      setState(() {
        isEmailValid = isValidNow;
      });
    }
  }

  void _sendOtp(BuildContext context) {
    context.read<AuthBloc>().add(SendOtp(email: emailController.text.trim()));
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F5F5),
        ),
        body: SafeArea(
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthSuccess) {
                showSuccessToast(
                    message: "An OTP is sent to your email address");
                context.pushNamed(
                  'verify-otp',
                  pathParameters: {"email": emailController.text.trim()},
                );
              } else if (state is AuthError) {
                showErrorToast(message: state.message);
              }
            },
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Image.asset(AppImages.logo, scale: 2),
                    const SizedBox(height: 20),
                    const Text(
                      "Welcome to Invetory Flow",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Enter your email address to receive an OTP.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: "john@email.com",
                        border: const OutlineInputBorder(),
                        errorText: emailController.text.isEmpty || isEmailValid
                            ? null
                            : "Enter a valid email address",
                      ),
                    ),
                    const Spacer(),
                    state is AuthLoading
                        ? const LoadingIndicator()
                        : FilledButton(
                            onPressed:
                                isEmailValid ? () => _sendOtp(context) : null,
                            child: const Text("Send OTP"),
                          ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
