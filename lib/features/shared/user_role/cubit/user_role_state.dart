part of 'user_role_cubit.dart';

class UserRoleState extends Equatable {
  final String? role;
  final String? roleId;
  final String? vendorId;

  const UserRoleState({this.role, this.roleId, this.vendorId});

  Map<String, dynamic> toMap() {
    return {
      'role': role,
      'roleId': roleId,
      'vendorId': vendorId,
    };
  }

  factory UserRoleState.fromMap(Map<String, dynamic> map) {
    return UserRoleState(
      role: map['role'] as String?,
      roleId: map['roleId'] as String?,
      vendorId: map['vendorId'] as String?,
    );
  }

  @override
  List<Object?> get props => [role, roleId, vendorId];

  @override
  String toString() =>
      'UserRoleState(role: $role, roleId: $roleId, vendorId: $vendorId)';
}

// Loading state
final class UserRoleStateLoading extends UserRoleState {}

// Error state
final class UserRoleStateError extends UserRoleState {
  final String message;

  const UserRoleStateError(this.message);

  @override
  List<Object?> get props => [message];
}

// Vendor state
final class VendorDetailsLoaded extends UserRoleState {
  const VendorDetailsLoaded({
    super.role,
    super.roleId,
  });
}

// Customer state
final class CustomerDetailsLoaded extends UserRoleState {

  const CustomerDetailsLoaded({
    super.vendorId,
    super.role,
    super.roleId,
  });
}
