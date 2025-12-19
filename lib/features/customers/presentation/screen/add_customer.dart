import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/customers/customers.dart';
import 'package:inventory_flow/features/customers/presentation/widget/invite_customer_sheet.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddCustomerWidget extends StatefulWidget {
  final String vendorId;
  const AddCustomerWidget({super.key, required this.vendorId});

  @override
  State<AddCustomerWidget> createState() => _AddCustomerWidgetState();
}

class _AddCustomerWidgetState extends State<AddCustomerWidget> {
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CustomersBloc>(),
      child: BlocConsumer<CustomersBloc, CustomersState>(
        listener: (context, state) {
          if (state is CustomersError) {
            showErrorToast(message: state.message);
          }
          if (state is CustomerAddedSuccessfully) {
            context.pop();
          }

          if (state is UserNotFound) {
            showModalBottomSheet(
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              barrierColor: Colors.black12,
              context: context,
              useSafeArea: true,
              builder: (context) {
                return InviteCustomerSheet(email: emailController.text.trim());
              },
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: AppBar(
              title: Text("Add Customer"),
            ),
            body: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      hintText: 'Email: e.g. john@email.com',
                    ),
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (emailController.text.trim() ==
                      getIt<SupabaseClient>().auth.currentUser!.email)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        "You cannot add yourself as a customer.",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  Spacer(),
                  state is CustomersActionInProgress
                      ? LoadingIndicator()
                      : FilledButton(
                          onPressed: () {
                            context.read<CustomersBloc>().add(
                                  AddNewCustomer(
                                    customerEmail: emailController.text.trim(),
                                    vendorId: widget.vendorId,
                                  ),
                                );
                          },
                          child: const Text('Add Customer'),
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
