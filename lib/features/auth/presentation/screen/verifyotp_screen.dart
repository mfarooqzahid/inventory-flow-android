import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/di/get_it.dart';
import '../bloc/auth_bloc.dart';

class VerifyotpScreen extends StatefulWidget {
  final String email;
  const VerifyotpScreen({super.key, required this.email});

  @override
  State<VerifyotpScreen> createState() => _VerifyotpScreenState();
}

class _VerifyotpScreenState extends State<VerifyotpScreen> {
  final otpController = TextEditingController();

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void initState() {
    otpController.addListener(_onTextChanged);
    super.initState();
  }

  @override
  void dispose() {
    otpController.dispose();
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
                showSuccessToast(message: "OTP verified successfully.");
                context.goNamed('splash');
              }
              if (state is AuthError) {
                showErrorToast(message: state.message);
              }
            },
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(children: [
                  Text(
                    "Verify OTP",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    "Please enter the OTP sent to your email address (${widget.email}).",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  TextField(
                    maxLength: 6,
                    maxLines: 1,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    controller: otpController,
                    onChanged: (value) {
                      if (value.length == 6) {
                        FocusScope.of(context).unfocus();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: " ------",
                      counterText: "",
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      letterSpacing: 20,
                    ),
                  ),
                  Spacer(),
                  (state is AuthLoading)
                      ? Center(child: LoadingIndicator())
                      : FilledButton(
                          // only enable the button if length is eq to 6
                          onPressed: otpController.text.trim().length != 6
                              ? null
                              : () => _verifyOtp(context),
                          child: Text("Verify OTP"),
                        ),
                ]),
              );
            },
          ),
        ),
      ),
    );
  }

  void _verifyOtp(BuildContext context) {
    context.read<AuthBloc>().add(VerifyOtp(
          email: widget.email,
          otp: otpController.text.trim(),
        ));
  }
}
