import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:inventory_flow/core/storage_service/storage_services.dart';
import 'package:inventory_flow/features/customers/customers.dart';
import 'package:inventory_flow/features/auth/auth.dart';
import 'package:inventory_flow/features/inventory/inventory.dart';
import 'package:inventory_flow/features/orders/orders_di.dart';
import 'package:inventory_flow/features/products/products.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import 'package:inventory_flow/features/shared/splash/splash.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';

final getIt = GetIt.instance;

void initDI({required SupabaseClient supabaseClient}) {
  getIt
    ..registerLazySingleton<SupabaseClient>(() => supabaseClient)
    ..registerLazySingleton(
        () => StorageServices(supabaseClient: getIt<SupabaseClient>()))
    ..registerLazySingleton<SupabaseStorageClient>(() => supabaseClient.storage)
    ..registerLazySingleton(() => FirebaseMessaging.instance);
    
  splashDI();
  authDI();
  profileDI();
  userRoleDI();
  customersDI();
  productDI();
  ordersDI();
  inventoryDI();
}
