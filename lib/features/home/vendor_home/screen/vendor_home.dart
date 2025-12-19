import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/config/firebase_messaging_service.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import '../widget/shortcut_card.dart';
import 'package:inventory_flow/features/orders/orders.dart';
import 'package:inventory_flow/features/customers/customers.dart';
import 'package:inventory_flow/features/products/products.dart';

import '../widget/dashboard_grid_card.dart';

class VendorHomeScreen extends StatefulWidget {
  final String vendorId;
  const VendorHomeScreen({super.key, required this.vendorId});

  @override
  State<VendorHomeScreen> createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends State<VendorHomeScreen> {
  final FirebaseMessagingService _messagingService = FirebaseMessagingService();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _messagingService.initNotifications();

    await _messagingService.subscribeToTopic('general');
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<ProfileBloc>().currentUser!;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    return Scaffold(
      appBar: AppBar(
        title: Text("Hi, ${currentUser.name.split(' ').first}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: RefreshIndicator(
          onRefresh: () async {
            // // Trigger events to reload data
            setState(() {});
          },
          child: NotificationListener(
            onNotification: (OverscrollIndicatorNotification overScroll) {
              overScroll.disallowIndicator();
              return true;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    // for the ipad with wider screen i want the cross access count to be 4
                    crossAxisCount: isTablet ? 4 : 2,
                    childAspectRatio: 1,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  delegate: SliverChildListDelegate.fixed(
                    [
                      BlocBuilder<OrderBloc, OrderState>(
                        bloc: getIt<OrderBloc>()
                          ..add(GetVendorCompletedOrdersCountEvent(
                              vendorId: widget.vendorId)),
                        builder: (context, state) {
                          return DashBoardGridCardwidget(
                            onTap: () {
                              context.pushNamed('vendor-completed-orders');
                            },
                            loading: state is! OrdersCountLoaded,
                            color: Colors.deepPurple,
                            icon: Icons.analytics_rounded,
                            title: "Completed Orders",
                            numberValue: (state is OrdersCountLoaded)
                                ? state.count.toString()
                                : "",
                          );
                        },
                      ),
                      BlocBuilder<OrderBloc, OrderState>(
                        bloc: getIt<OrderBloc>()
                          ..add(GetVendorPendingOrdersCountEvent(
                              vendorId: widget.vendorId)),
                        builder: (context, state) {
                          return DashBoardGridCardwidget(
                            onTap: () {
                              context.pushNamed('vendor-pending-orders');
                            },
                            loading: state is! OrdersCountLoaded,
                            color: Colors.pink,
                            icon: Icons.drafts_rounded,
                            title: "Pending Orders",
                            numberValue: (state is OrdersCountLoaded)
                                ? state.count.toString()
                                : "",
                          );
                        },
                      ),
                      BlocBuilder<ProductBloc, ProductState>(
                        bloc: getIt<ProductBloc>()
                          ..add(GetProductCount(widget.vendorId)),
                        builder: (context, state) {
                          return DashBoardGridCardwidget(
                            onTap: () {
                              context.pushNamed('manage-products');
                            },
                            loading: state is! ProductCountLoaded,
                            color: Colors.lightBlue,
                            icon: Icons.category,
                            title: "Products",
                            numberValue: (state is ProductCountLoaded)
                                ? state.count.toString()
                                : "",
                          );
                        },
                      ),
                      BlocBuilder<CustomersBloc, CustomersState>(
                        bloc: getIt<CustomersBloc>()
                          ..add(
                            GetCustomerCount(vendorId: widget.vendorId),
                          ),
                        builder: (context, state) {
                          return DashBoardGridCardwidget(
                            onTap: () {
                              context.pushNamed("manage-customers");
                            },
                            loading: state is! CustomerCountLoaded,
                            color: Colors.orange,
                            icon: Icons.people,
                            title: "Customers",
                            numberValue: (state is CustomerCountLoaded)
                                ? state.count.toString()
                                : "",
                          );
                        },
                      ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      "Shortcuts",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  delegate: SliverChildListDelegate.fixed(
                    [
                      DashboardShortcutCard(
                        icon: Icons.add_circle,
                        lable: "Add Product",
                        color: Colors.lightBlue,
                        onTap: () => context.pushNamed("add-product"),
                      ),
                      DashboardShortcutCard(
                        onTap: () => context.pushNamed("add-customer"),
                        icon: Icons.person_add_alt_1_rounded,
                        lable: "Add Customer",
                        color: Colors.orange.shade400,
                      ),
                      DashboardShortcutCard(
                        onTap: () => context.pushNamed("settings"),
                        icon: Icons.settings_rounded,
                        lable: "Settings",
                        color: Colors.deepPurple.shade400,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ClipRRect coloredBox() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: Colors.grey.shade300,
        child: const SizedBox(),
      ),
    );
  }
}
