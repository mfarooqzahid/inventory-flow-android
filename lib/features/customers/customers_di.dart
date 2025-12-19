import 'package:inventory_flow/di/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/data_sources/remote_data_source.dart';
import 'data/repository/customers_repository.dart';
import 'presentation/bloc/customers_bloc.dart';

void customersDI() {
  getIt
    ..registerSingleton<CustomersRemoteDataSource>(
      CustomersRemoteDataSourceImpl(supabaseClient: getIt<SupabaseClient>()),
    )
    ..registerLazySingleton(
      () => CustomersRepositoryImpl(
          customersRemoteDataSource: getIt<CustomersRemoteDataSource>()),
    )
    ..registerFactory(
      () =>
          CustomersBloc(customersRepository: getIt<CustomersRepositoryImpl>()),
    );
}
