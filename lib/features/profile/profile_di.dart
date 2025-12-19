import 'package:supabase_flutter/supabase_flutter.dart';

import '../../di/get_it.dart';
import "data/data_sources/remote_data_sources.dart";
import 'data/repository/profile_repository.dart';
import 'presentation/bloc/profile_bloc.dart';

void profileDI() {
  getIt
    ..registerLazySingleton(() => ProfileRemoteDataSourcesImpl(
          supabaseClient: getIt<SupabaseClient>(),
        ))
    ..registerLazySingleton(() => ProfileRepositoryImpl(
          remoteDataSources: getIt<ProfileRemoteDataSourcesImpl>(),
        ))
    ..registerFactory(
      () => ProfileBloc(profileRepository: getIt<ProfileRepositoryImpl>()),
    );
}
