import 'package:inventory_flow/core/storage_service/storage_services.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'data/data_source/remote_data_source.dart';
import 'data/repository/product_repository.dart';
import 'presentation/bloc/product_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void productDI() {
  getIt
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(
        supabaseClient: getIt<SupabaseClient>(),
      ),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(
          remoteDataSource: getIt<ProductRemoteDataSource>()),
    )
    ..registerFactory(
      () => ProductBloc(
        productRepository: getIt<ProductRepository>(),
        storageServices: getIt<StorageServices>(),
      ),
    );
}
