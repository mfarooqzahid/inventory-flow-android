import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_transitions/go_transitions.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/auth/auth.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/features/orders/orders.dart';
import 'package:inventory_flow/features/products/products.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import 'package:inventory_flow/features/shared/settings/settings.dart';

import 'package:inventory_flow/features/shared/user_role/user_role.dart';
import 'package:inventory_flow/features/customers/customers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:inventory_flow/features/shared/deactivated_screen.dart';
import 'package:inventory_flow/features/shared/pending_screen.dart';
import 'package:inventory_flow/features/home/home.dart';
import 'package:inventory_flow/features/shared/error/errorview.dart';
import 'package:inventory_flow/features/shared/splash/splash.dart';

final GoRouter router = GoRouter(
  initialLocation: "/splash",
  errorBuilder: (context, state) => const ErrorView(),
  routes: [
    // ===== PUBLIC ROUTES =====
    GoRoute(
      path: "/splash",
      name: "splash",
      redirect: (context, state) {
        final user = getIt<SupabaseClient>().auth.currentUser;
        if (user == null) {
          return "/auth";
        }

        return null;
      },
      builder: (context, state) => const SplashScreen(),
      pageBuilder: GoTransitions.fade.call,
    ),

    GoRoute(
      path: "/auth",
      name: "auth",
      builder: (context, state) => const AuthScreen(),
    ),

    GoRoute(
      path: '/verify-otp/:email',
      name: 'verify-otp',
      builder: (_, state) => VerifyotpScreen(
        email: state.pathParameters["email"] ?? "",
      ),
    ),

    // ===== ONBOARDING ROUTES =====
    GoRoute(
      path: "/pending-approval",
      name: "pending-approval",
      builder: (context, state) => const PendingScreen(),
    ),

    GoRoute(
      path: "/deactivated-account",
      name: "deactivated-account",
      builder: (context, state) => const DeactivatedScreen(),
    ),

    GoRoute(
      path: "/select-role",
      name: "select-role",
      builder: (context, state) => const SelectUserRoleScreen(),
    ),

    GoRoute(
      path: "/complete-profile",
      name: "complete-profile",
      builder: (_, __) => CompleteProfileScreen(),
    ),

    // ===== CUSTOMER ROUTES =====
    GoRoute(
      path: "/customer/home",
      name: "customer-home",
      builder: (context, state) => CustomerHomeScreen(
        customerId: context.read<UserRoleCubit>().state.roleId ?? "",
      ),
    ),
    GoRoute(
      path: "/customer/pending",
      name: "customer-pending-orders",
      builder: (context, state) => PendingOrdersScreen(
        customerId: context.read<UserRoleCubit>().state.roleId ?? "",
      ),
    ),

    // ShellRoute(
    //   builder: (context, state, child) => CustomerHomeScreen(customerId: customerId),
    //   routes: [GoRoute(path: "/customer/")],
    // ),

    // ===== VENDOR ROUTES =====
    GoRoute(
      path: "/vendor/home",
      name: "vendor-home",
      builder: (context, state) => VendorHomeScreen(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? '',
      ),
    ),

    GoRoute(
      path: "/vendor/products",
      name: "manage-products",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<ProductBloc>(),
        child: ProductsScreen(
          vendorId: context.read<UserRoleCubit>().state.roleId ?? '',
        ),
      ),
    ),

    GoRoute(
      path: "/vendor/products/add",
      name: "add-product",
      builder: (context, state) => AddProducts(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? '',
        productModel: state.extra as ProductModel?,
      ),
    ),

    GoRoute(
      path: "/vendor/products/edit",
      name: "edit-product",
      builder: (context, state) => AddProducts(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? '',
        productModel: state.extra as ProductModel?,
      ),
    ),

    GoRoute(
      path: "/vendor/customers",
      name: "manage-customers",
      builder: (context, state) => CustomersScreen(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? '',
      ),
    ),

    GoRoute(
      path: "/vendor/customers/add",
      name: "add-customer",
      builder: (context, state) => AddCustomerWidget(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? '',
      ),
    ),

    GoRoute(
      path: "/vendor/orders/pending",
      name: "vendor-pending-orders",
      builder: (context, state) => PendingOrdersScreen(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? "",
      ),
    ),
    GoRoute(
      path: "/vendor/orders/completed",
      name: "vendor-completed-orders",
      builder: (context, state) => CompletedOrdersScreen(
        vendorId: context.read<UserRoleCubit>().state.roleId ?? "",
      ),
    ),

    // ===== SHARED ROUTES =====
    GoRoute(
      path: "/product-details/:id",
      name: "product-details",
      builder: (context, state) {
        final productId = state.pathParameters['id'];
        if (productId != null) {
          // You can fetch product by ID here or pass ID to screen
          return ProductDetailsScreen(productId: productId);
        } else {
          return const ErrorView();
        }
      },
    ),

    GoRoute(
      path: "/order-details/:id",
      name: "order-details",
      builder: (context, state) {
        final orderId = state.pathParameters['id'];
        if (orderId != null) {
          return OrderDetailsScreen(orderId: orderId);
        } else {
          return const ErrorView();
        }
      },
    ),

    GoRoute(
      path: "/profile",
      name: "profile",
      builder: (context, state) => const ProfileScreen(),
    ),

    GoRoute(
      path: "/user-profile/:id",
      name: "user-profile",
      builder: (context, state) => UserProfileViewScreen(
        userId: state.pathParameters["id"] ?? "",
      ),
    ),

    GoRoute(
      path: "/settings",
      name: "settings",
      builder: (context, state) => SettingsScreen(),
    ),
    GoRoute(
      path: "/settings/notification",
      name: "notification-settings",
      builder: (context, state) => NotificationSettingsPage(),
    ),
    GoRoute(
      path: "/settings/help",
      name: "help-support",
      builder: (context, state) => HelpSupportPage(),
    ),

    GoRoute(
      path: "/settings/help/send-message/:type/:title",
      name: "send-message",
      builder: (context, state) => MessageScreen(
        title: state.pathParameters['title'] ?? '',
        type: state.pathParameters['type'] ?? 'other',
      ),
    ),
  ],
);
