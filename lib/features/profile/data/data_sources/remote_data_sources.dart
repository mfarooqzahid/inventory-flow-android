import 'package:inventory_flow/core/logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/user.dart';

abstract class ProfileRemoteDataSources {
  Future<UserModel> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  });
  Future<UserModel?> getUserProfile(String userId);
  Future<void> createUserProfile(UserModel userModel);
}

class ProfileRemoteDataSourcesImpl implements ProfileRemoteDataSources {
  final SupabaseClient supabaseClient;
  const ProfileRemoteDataSourcesImpl({required this.supabaseClient});
  @override
  Future<UserModel> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final updatedUser = await supabaseClient
          .from('users')
          .update(data)
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromMap(updatedUser);
    } catch (e) {
      Logger.log(
          "ProfileRemoteDataSourcesImpl[updateUserProfile()] Error: ${e.toString()}");
      if (e is PostgrestException) {
        throw Exception('Failed to update user profile: ${e.message}');
      } else {
        throw Exception('An unknown error occurred while updating profile');
      }
    }
  }

  @override
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response = await supabaseClient
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) {
        return null; // No user found with the given ID
      }
      return UserModel.fromMap(response);
    } catch (e) {
      Logger.log(
          "ProfileRemoteDataSourcesImpl[getUserProfile()] Error: ${e.toString()}");
      if (e is PostgrestException) {
        throw Exception(e.message);
      } else {
        throw Exception('An unknown error occurred while fetching profile');
      }
    }
  }

  @override
  Future<void> createUserProfile(UserModel userModel) async {
    try {
      await supabaseClient.from('users').insert(userModel.toMap());
    } catch (e) {
      Logger.log(
          "ProfileRemoteDataSourcesImpl[createProfile()] Error: ${e.toString()}");
      if (e is PostgrestException) {
        throw Exception(e.message);
      } else {
        throw Exception('An unknown error occurred while creating profile');
      }
    }
  }
}
