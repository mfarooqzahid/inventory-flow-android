import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inventory_flow/features/profile/profile.dart';

part 'navigation_state.dart';

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(NavigationInitial());

  void handleUserNavigation({
    required UserModel? user,
    required String? role,
  }) {
    emit(NavigationProgress());

    if (user == null) {
      emit(CompleteProfile());
      return;
    }

    if (user.status == 'pending') {
      emit(PendingApproval());
    } else if (user.status == 'deactivated') {
      emit(DeactivatedAccount());
    } else if (user.status == 'approved') {
      if (role == null || role.isEmpty) {
        emit(SelectUserRole());
      } else {
        emit(NavigateToHome(role));
      }
    } else {
      emit(NavigationError());
    }
  }
}
