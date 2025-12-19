import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/core/config/firebase_messaging_service.dart';
import 'package:inventory_flow/features/inventory/inventory.dart';
import 'package:inventory_flow/features/products/products.dart';
import 'package:inventory_flow/features/shared/settings/settings.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';

class CustomerHomeScreen extends StatefulWidget {
  final String customerId;

  const CustomerHomeScreen({super.key, required this.customerId});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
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
    // Vendor's id, the customer is associated with
    final vendorId = context.read<UserRoleCubit>().state.vendorId;
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        inactiveColor: CupertinoColors.systemGrey,
        backgroundColor: CupertinoColors.systemBackground,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.cube_box),
            label: "Inventory",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store_outlined),
            label: "Products",
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            label: "Profile",
          ),
        ],
      ),
      
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoTabView(
              builder: (context) =>
                  InventoryScreen(customerId: widget.customerId),
            );
          case 1:
            return CupertinoTabView(
              builder: (context) =>
                  ProductsScreen(vendorId: vendorId ?? "some-random-value"),
            );
          case 2:
            return CupertinoTabView(
              builder: (context) => SettingsScreen(),
            );
          default:
            return CupertinoTabView(
              builder: (context) =>
                  InventoryScreen(customerId: widget.customerId),
            );
        }
      },
    );
  }
}
