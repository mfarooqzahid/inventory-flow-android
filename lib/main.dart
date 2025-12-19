import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// import 'package:inventory_flow/core/config/firebase_messaging_service.dart';
import 'package:inventory_flow/core/utils/statusbar_color.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:inventory_flow/features/profile/profile.dart';
import 'package:inventory_flow/features/shared/splash/splash.dart';
import 'package:inventory_flow/features/shared/user_role/user_role.dart';
import 'package:inventory_flow/routes/app_router.dart';
import 'package:inventory_flow/theme/app_theme.dart';

import '/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await dotenv.load();

  final supabase = await Supabase.initialize(
    url: dotenv.get('PROJECT_URL'),
    anonKey: dotenv.get('ANON_KEY'),
  );

  HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(
    (await getTemporaryDirectory()).path,
  ));

  initDI(supabaseClient: supabase.client);

  // final firebaseMessagingService = FirebaseMessagingService();
  // await firebaseMessagingService.initNotifications();

  setStatusbarIconColor(Brightness.dark);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // final FirebaseMessagingService _messagingService = FirebaseMessagingService();
  @override
  void initState() {
    super.initState();
    // _initializeNotifications();
  }

  // Future<void> _initializeNotifications() async {
  //   await _messagingService.initNotifications();

  //   await _messagingService.subscribeToTopic('general');
  // }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<NavigationCubit>()),
        BlocProvider(create: (_) => getIt<ProfileBloc>()),
        BlocProvider(create: (_) => getIt<UserRoleCubit>()),
      ],
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: MaterialApp.router(
          title: "Inventory Flow",
          debugShowCheckedModeBanner: false,
          routeInformationProvider: router.routeInformationProvider,
          routeInformationParser: router.routeInformationParser,
          routerDelegate: router.routerDelegate,
          theme: appThemeData,
        ),
      ),
    );
  }
}
