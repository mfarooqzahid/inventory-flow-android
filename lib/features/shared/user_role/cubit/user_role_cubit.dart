import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../repository/user_role_repository.dart';

part 'user_role_state.dart';

class UserRoleCubit extends HydratedCubit<UserRoleState> {
  final UserRoleRepository userRoleRepository;

  UserRoleCubit({required this.userRoleRepository})
      : super(const UserRoleState());

  /// Set the role manually
  void setData(String role, String id, {String? vendorId}) {
    emit(UserRoleState(role: role, roleId: id, vendorId: vendorId));
  }

  @override
  Future<void> clear() {
    emit(const UserRoleState());
    return super.clear();
  }

  /// Fetch vendor ID for a given user
  Future<void> getVendorId({required String userId}) async {
    emit(UserRoleStateLoading());

    final result = await userRoleRepository.getVendorId(userId: userId);
    result.fold(
      (failure) => emit(UserRoleStateError(failure.message)),
      (vendorId) => emit(VendorDetailsLoaded(
        role: 'vendor',
        roleId: vendorId,
      )),
    );
  }

  /// Fetch customer info and related vendor ID
  Future<void> getCustomerData({required String userId}) async {
    emit(UserRoleStateLoading());

    final result = await userRoleRepository.getCustomerData(userId: userId);
    result.fold(
      (failure) => emit(UserRoleStateError(failure.message)),
      (data) {
        if (data != null) {
          emit(CustomerDetailsLoaded(
            vendorId: data["vendor_id"],
            role: 'customer',
            roleId: data["id"],
          ));
        } else {
          emit(const UserRoleStateError(
            "This account is not associated with any vendor",
          ));
        }
      },
    );
  }

  @override
  UserRoleState? fromJson(Map<String, dynamic> json) {
    try {
      return UserRoleState.fromMap(json);
    } catch (_) {
      return const UserRoleStateError(
        "Something went wrong retrieving the role data",
      );
    }
  }

  @override
  Map<String, dynamic>? toJson(UserRoleState state) {
    return state.toMap();
  }

  // Convenient getters
  String? get role => state.role;
  String? get roleId => state.roleId;
  String? get vendorId => state.vendorId;
}
