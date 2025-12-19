import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/model/user.dart';
import '../../data/repository/profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository profileRepository;
  UserModel? _currentUser; // for caching user data

  ProfileBloc({required this.profileRepository}) : super(ProfileInitial()) {
    on<UpdateUserProfile>(_onUpdateUserProfil);
    on<GetUserProfile>(_onGetUserProfile);
    on<SubmitProfile>(_onSubmitProfile);
  }

  UserModel? get currentUser => _currentUser;

  Future<void> _onUpdateUserProfil(
      UpdateUserProfile event, Emitter emit) async {
    emit(ProfileLoading());

    final result = await profileRepository.updateUserProfile(
      data: event.data,
      userId: event.userId,
    );

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (user) {
        _currentUser = user;
        emit(ProfileLoaded(user: user));
      },
    );
  }

  Future<void> _onGetUserProfile(GetUserProfile event, Emitter emit) async {
    emit(ProfileLoading());

    final result = await profileRepository.getUserProfile(event.userId);

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (user) {
        _currentUser = user;
        emit(ProfileLoaded(user: user));
      },
    );
  }

  Future<void> _onSubmitProfile(
      SubmitProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    final result = await profileRepository.createUserProfile(event.userModel);

    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (_) => emit(ProfileCreated()),
    );
  }
}
