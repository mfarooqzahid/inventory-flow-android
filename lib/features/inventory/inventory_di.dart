import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:inventory_flow/di/get_it.dart';

import 'data/data_sources/remote_data_source.dart';
import 'data/repository/inventory_repository.dart';
import 'presentation/bloc/inventory_bloc.dart';

void inventoryDI() {
  getIt
    ..registerLazySingleton<InventoryRemoteDataSource>(
      () => InventoryRemoteDataSourceImpl(
          supabaseClient: getIt<SupabaseClient>()),
    )
    ..registerLazySingleton<InventoryRepository>(
      () => InventoryRepositoryImpl(
          remoteDataSource: getIt<InventoryRemoteDataSource>()),
    )
    ..registerFactory(
      () => InventoryBloc(inventoryRepository: getIt<InventoryRepository>()),
    );
}
