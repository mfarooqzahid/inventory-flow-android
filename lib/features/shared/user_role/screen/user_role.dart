import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/shared/settings/presentation/widget/signout_tile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cubit/user_role_cubit.dart';

class SelectUserRoleScreen extends StatefulWidget {
  const SelectUserRoleScreen({super.key});

  @override
  State<SelectUserRoleScreen> createState() => _SelectUserRoleScreenState();
}

class _SelectUserRoleScreenState extends State<SelectUserRoleScreen> {
  late String selectedRole;
  late String userId;

  @override
  void initState() {
    selectedRole = "vendor"; // Default role
    userId = getIt<SupabaseClient>().auth.currentUser!.id;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserRoleCubit, UserRoleState>(
      listener: (context, state) {
        if (state is VendorDetailsLoaded || state is CustomerDetailsLoaded) {
          context.goNamed('splash');
        }

        if (state is UserRoleStateError) {
          showErrorToast(message: state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              "Choose Your Role",
            ),
            actions: [SignoutWidget.icon()],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      text:
                          "Please select your role to get started. Choose 'Vendor' if you want to manage inventory and sell products, or 'Customer' if you want to browse and purchase items.\n\n",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                      children: [
                        const TextSpan(
                          text:
                              "Note: To continue as a customer, you must first be associated with a vendor. ",
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const TextSpan(
                          text:
                              "If you're trying to sign up as a customer, please ask your vendor to add you to their customer list by submitting your email through their vendor dashboard. ",
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const TextSpan(
                          text:
                              "Once they do, you'll be able to log in and access their product catalog.",
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    title: const Text("I'm a Vendor"),
                    leading: const Icon(Icons.store_rounded),
                    trailing: selectedRole == "vendor"
                        ? const Icon(Icons.check_circle,
                            color: Colors.deepPurple)
                        : null,
                    // selected: selectedRole == "vendor",
                    onTap: () {
                      setState(() {
                        selectedRole = "vendor";
                      });
                    },
                  ),
                  ListTile(
                    title: const Text("I'm a Customer"),
                    leading: const Icon(Icons.person_rounded),
                    onTap: () {
                      setState(() {
                        selectedRole = "customer";
                      });
                    },
                    trailing: selectedRole == "customer"
                        ? const Icon(Icons.check_circle,
                            color: Colors.deepPurple)
                        : null,
                    // selected: selectedRole == "customer",
                  ),
                  Spacer(),
                  state is UserRoleStateLoading
                      ? const LoadingIndicator()

                      // save user role
                      : FilledButton(
                          onPressed: _saveUserRole,
                          child: const Text("Continue"),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _saveUserRole() {
    if (selectedRole == "vendor") {
      context.read<UserRoleCubit>().getVendorId(userId: userId);
    }
    if (selectedRole == "customer") {
      context.read<UserRoleCubit>().getCustomerData(userId: userId);
    }
  }
}
