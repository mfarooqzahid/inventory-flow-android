import 'package:inventory_flow/di/get_it.dart';
import 'cubit/navigation_cubit.dart';

void splashDI() {
  getIt.registerFactory(() => NavigationCubit());
}
