import 'package:inventory_flow/di/get_it.dart';
import 'data/repository/auth_repository.dart';
import 'presentation/bloc/auth_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void authDI() {
  // Auth - Login
  getIt
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(supabaseClient: getIt<SupabaseClient>()),
    )
    ..registerFactory(
      () => AuthBloc(authRepository: getIt<AuthRepository>()),
    );
}
