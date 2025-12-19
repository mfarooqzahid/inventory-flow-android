import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/orders/presentation/bloc/order_bloc.dart';
import 'package:inventory_flow/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:inventory_flow/features/shared/settings/presentation/widget/delete_account_tile.dart';
import 'package:inventory_flow/features/shared/settings/presentation/widget/signout_tile.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<ProfileBloc>().currentUser!;
    final currentRole = context.read<UserRoleCubit>().state.role;
    final customerId = context.read<UserRoleCubit>().state.roleId;

    return Scaffold(
      appBar: AppBar(
        title: Text("Settings"),
      ),
      body: NotificationListener(
        onNotification: (OverscrollIndicatorNotification notification) {
          notification.disallowIndicator();
          return true;
        },
        child: ListView(
          padding: const EdgeInsets.all(8),
          children: [
            ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () {
                context.pushNamed("profile");
              },
              leading: CircleAvatar(
                backgroundColor: Colors.grey.shade300,
                child: Icon(Icons.person_rounded),
              ),
              title: Text(currentUser.name),
              subtitle: Text(currentUser.email),
              trailing: Icon(Icons.arrow_forward_ios_rounded),
            ),
            const SizedBox(height: 10),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: ListTile.divideTiles(
                  context: context,
                  tiles: [
                    if (currentRole == "customer")
                      ListTile(
                        onTap: () async {
                          // this is the vendor id the user(customer) is associated with
                          final vendorId =
                              context.read<UserRoleCubit>().vendorId!;

                          final response = await getIt<SupabaseClient>()
                              .from("vendors")
                              .select('user_id')
                              .eq('id', vendorId)
                              .single();

                          if (!context.mounted) return;
                          context.pushNamed(
                            'user-profile',
                            pathParameters: {"id": response["user_id"]},
                          );
                        },
                        title: Text("Vendor"),
                        trailing: Icon(Icons.store_outlined),
                      ),

                    if (currentRole == "customer")
                      BlocBuilder<OrderBloc, OrderState>(
                        bloc: getIt<OrderBloc>()
                          ..add(GetCustomerPendingOrdersCountEvent(
                            customerId: customerId ?? "",
                          )),
                        builder: (context, state) {
                          return ListTile(
                            onTap: () {
                              context.pushNamed("customer-pending-orders");
                            },
                            title: Text("Pending Orders"),
                            trailing: Badge.count(
                              count: (state is OrdersCountLoaded)
                                  ? state.count
                                  : 0,
                              backgroundColor: Colors.deepPurple.shade300,
                              child: Icon(Icons.pending_actions),
                            ),
                          );
                        },
                      ),

                    ListTile(
                      onTap: () {
                        context.pushNamed('select-role');
                      },
                      title: Text("Select role"),
                      trailing: Icon(CupertinoIcons.arrow_clockwise),
                    ),

                    ListTile(
                      onTap: () {
                        context.pushNamed('help-support');
                      },
                      title: Text("Help & Support"),
                      trailing: Icon(CupertinoIcons.chat_bubble),
                    ),

                    ListTile(
                      onTap: () {
                        context.pushNamed('notification-settings');
                      },
                      title: Text("Notification"),
                      trailing: Icon(CupertinoIcons.bell),
                    ),
                    // Logout
                    SignoutWidget.tile(),
                    // delete account
                    DeleteAccountTile(),
                  ],
                ).toList(),
              ),
            )
          ],
        ),
      ),
    );
  }
}
