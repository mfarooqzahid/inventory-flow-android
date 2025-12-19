import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/bottom_sheet_widget.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/customers/customers.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';

class InviteCustomerSheet extends StatelessWidget {
  final String email;
  const InviteCustomerSheet({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<CustomersBloc>(),
      child: BlocConsumer<CustomersBloc, CustomersState>(
        listener: (context, state) {
          if (state is CustomersError) {
            showErrorToast(message: state.message);
          }
          if (state is CustomerInvited) {
            showSuccessToast(message: "Invitation sent successfully.");
            context.pop();
          }
        },
        builder: (context, state) {
          return BottomSheetWidget(
            canClose: state is! CustomersActionInProgress,
            title: "Invite Customer",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: 15,
              children: [
                // // Icon + title
                Column(
                  children: [
                    Icon(CupertinoIcons.person_add_solid, size: 48),
                    Text(
                      email,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                // Info message
                Text(
                    "This user doesn't exist in our system yet. Send them an invite and once they accept, they will be added to your customer list.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    )),

                state is CustomersActionInProgress
                    ? LoadingIndicator()
                    : FilledButton(
                        onPressed: () {
                          context.read<CustomersBloc>().add(InviteCustomer(
                              email: email,
                              vendorId:
                                  context.read<UserRoleCubit>().state.roleId ??
                                      ""));
                        },
                        child: Text('Send Invitation'),
                      )
              ],
            ),
          );
        },
      ),
    );
  }
}
