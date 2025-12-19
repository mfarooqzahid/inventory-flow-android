import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/auth/auth.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DeleteAccountTile extends StatelessWidget {
  const DeleteAccountTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Future.wait([context.read<UserRoleCubit>().clear()]).then((_) {
              if (context.mounted) {
                context.pop();
                context.goNamed("auth");
              }
            });
          }

          if (state is AuthError) {
            context.pop();
            showErrorToast(message: state.message);
          }
        },
        builder: (context, state) {
          final userId = getIt<SupabaseClient>().auth.currentUser?.id;

          return ListTile(
            onTap: () {
              showDialog(
                context: context,
                barrierDismissible: state is! AuthLoading,
                builder: (dialogContext) {
                  return BlocProvider.value(
                    value: context.read<AuthBloc>(),
                    child: BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, dialogState) {
                        return AlertDialog(
                          title: const Text("Delete Account?"),
                          content: const Text(
                            "Are you sure you want to delete your account? "
                            "This action is permanent and cannot be undone.",
                          ),
                          backgroundColor: Colors.white,
                          insetPadding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          actions: [
                            dialogState is AuthLoading
                                ? Center(child: const LoadingIndicator())
                                : FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    onPressed: () {
                                      if (!dialogContext.mounted ||
                                          userId == null) {
                                        return;
                                      }
                                      context.read<AuthBloc>().add(
                                            DeleteAccount(userId: userId),
                                          );
                                    },
                                    child: const Text("Delete my account"),
                                  ),
                          ],
                        );
                      },
                    ),
                  );
                },
              );
            },
            title: const Text("Delete Account"),
            trailing: const Icon(CupertinoIcons.delete, color: Colors.red),
          );
        },
      ),
    );
  }
}
