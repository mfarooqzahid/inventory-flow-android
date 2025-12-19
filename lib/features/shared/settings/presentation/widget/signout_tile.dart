import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/features/auth/auth.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';

class SignoutWidget extends StatelessWidget {
  final bool _isIcon;

  const SignoutWidget.tile({super.key}) : _isIcon = false;
  const SignoutWidget.icon({super.key}) : _isIcon = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) context.goNamed("splash");
          if (state is AuthError) showErrorToast(message: state.message);
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          Future<void> signout() async {
            await context.read<UserRoleCubit>().clear();
            if (!context.mounted) return;
            context.read<AuthBloc>().add(Signout());
          }

          return _isIcon
              ? IconButton(
                  onPressed: isLoading ? null : signout,
                  icon: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: LoadingIndicator(raduis: 12),
                        )
                      : const Icon(CupertinoIcons.power),
                )
              : ListTile(
                  onTap: signout,
                  title: const Text("Logout"),
                  trailing: isLoading
                      ? const LoadingIndicator(raduis: 25)
                      : const Icon(CupertinoIcons.power),
                );
        },
      ),
    );
  }
}
