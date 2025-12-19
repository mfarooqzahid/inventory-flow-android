part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

final class SubmitProfile extends ProfileEvent {
  final UserModel userModel;
  const SubmitProfile({required this.userModel});
}

class UpdateUserProfile extends ProfileEvent {
  final String userId;
  final Map<String, dynamic> data;

  const UpdateUserProfile({
    required this.userId,
    required this.data,
  });
}

class GetUserProfile extends ProfileEvent {
  final String userId;
  const GetUserProfile({required this.userId});
}
