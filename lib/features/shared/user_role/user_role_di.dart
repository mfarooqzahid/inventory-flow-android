import 'package:inventory_flow/di/get_it.dart';
import 'cubit/user_role_cubit.dart';
import 'repository/user_role_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void userRoleDI() {
  getIt
    ..registerLazySingleton<UserRoleRepository>(
      () => UserRoleRepositoryImpl(supabaseClient: getIt<SupabaseClient>()),
    )
    ..registerFactory(
      () => UserRoleCubit(userRoleRepository: getIt<UserRoleRepository>()),
    );
}
