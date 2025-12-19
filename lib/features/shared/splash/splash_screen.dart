import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_flow/core/logger/logger.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import '../user_role/cubit/user_role_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '/core/config/assets/images.dart';
import '/core/utils/snakbar_family.dart';

import 'cubit/navigation_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  void _initializeApp() {
    if (!mounted) return;
    final user = getIt<SupabaseClient>().auth.currentUser;

    // get the profile data
    context.read<ProfileBloc>().add((GetUserProfile(userId: user?.id ?? "")));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileBloc, ProfileState>(
          listener: _profileListener,
        ),
        BlocListener<NavigationCubit, NavigationState>(
          listener: _navigationStateListener,
        ),
      ],
      child: Scaffold(
        body: Stack(
          children: [
            _buildBackgroundBlur(top: true),
            _buildBackgroundBlur(top: false),
            Center(child: Image.asset(AppImages.logo, scale: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundBlur({required bool top}) {
    return Positioned(
      top: top ? 0 : null,
      bottom: !top ? 0 : null,
      left: top ? null : 0,
      right: top ? 0 : null,
      child: Container(
        height: 200,
        width: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.deepPurple.shade500.withAlpha(50),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
          child: const SizedBox.square(dimension: 100),
        ),
      ),
    );
  }

  void _profileListener(BuildContext context, ProfileState state) {
    if (state is ProfileLoaded) {
      final user = state.user;
      final role = context.read<UserRoleCubit>().state.role;

      context.read<NavigationCubit>().handleUserNavigation(
            user: user,
            role: role,
          );
    } else if (state is ProfileError) {
      showErrorToast(message: state.message);
      context.goNamed('auth');
    }
  }

  void _navigationStateListener(BuildContext context, NavigationState state) {
    Logger.log(state.toString());
    if (state is SelectUserRole) {
      context.goNamed("select-role");
    }

    if (state is CompleteProfile) {
      context.goNamed("complete-profile");
    }

    if (state is PendingApproval) {
      context.goNamed("pending-approval");
    }

    if (state is DeactivatedAccount) {
      context.goNamed("deactivated-account");
    }

    if (state is NavigateToHome) {
      if (state.role == "vendor") {
        context.goNamed("vendor-home");
      }
      if (state.role == "customer") {
        context.goNamed("customer-home");
      }
    }
  }
}
