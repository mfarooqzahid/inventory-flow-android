import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/orders/data/data_source/remote_data_source.dart';
import 'package:inventory_flow/features/orders/data/repository/order_repository.dart';
import 'package:inventory_flow/features/orders/presentation/bloc/order_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void ordersDI() {
  getIt
    ..registerLazySingleton<OrderRemoteDataSource>(
      () => OrderRemoteDataSourceImpl(supabaseClient: getIt<SupabaseClient>()),
    )
    ..registerLazySingleton<OrderRepository>(
      () =>
          OrderRepositoryImpl(remoteDataSource: getIt<OrderRemoteDataSource>()),
    )
    ..registerFactory(
      () => OrderBloc(orderRepository: getIt<OrderRepository>()),
    );
}
