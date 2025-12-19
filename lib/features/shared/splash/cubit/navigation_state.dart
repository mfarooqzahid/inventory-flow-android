// Navigation_state.dart
part of 'navigation_cubit.dart';

abstract class NavigationState {}

class NavigationInitial extends NavigationState {}

class NavigationProgress extends NavigationState {}

class SelectUserRole extends NavigationState {}

class CompleteProfile extends NavigationState {}

class PendingApproval extends NavigationState {}

class DeactivatedAccount extends NavigationState {}

class NavigateToHome extends NavigationState {
  final String role;
  NavigateToHome(this.role);
}

class NavigationError extends NavigationState {}
