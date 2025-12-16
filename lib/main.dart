import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/routes/app_routes.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/cubit/login_cubit.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/login_page.dart';

/// MAIN - Application Entry Point
/// 
/// WHAT: Sets up the app, provides dependencies, configures routing
/// WHY: This is where everything comes together
/// 
/// Key Concepts:
/// 1. BlocProvider: Provides Cubit to widget tree (dependency injection)
/// 2. MaterialApp: Root widget, configures routing
/// 3. Dependency Injection: Create repository → create cubit → provide to app
/// 
/// Architecture Setup:
/// Repository → Cubit → BlocProvider → App
/// 
/// Why BlocProvider?
/// - Makes Cubit available to all child widgets
/// - Manages Cubit lifecycle (creates/disposes)
/// - Single instance shared across app

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create repository (data layer)
    final AuthRepository authRepository = AuthRepositoryImpl();

    // Create cubit with repository (presentation layer)
    final LoginCubit loginCubit = LoginCubit(authRepository: authRepository);

    return MaterialApp(
      title: 'Secure Login App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      
      // Provide Cubit to entire app
      // BlocProvider.value: Use existing cubit instance
      // BlocProvider: Create new cubit (alternative approach)
      home: BlocProvider<LoginCubit>.value(
        value: loginCubit,
        child: const LoginPage(),
      ),

      // Named routes configuration
      routes: {
        AppRoutes.login: (context) => BlocProvider<LoginCubit>.value(
              value: loginCubit,
              child: const LoginPage(),
            ),
        AppRoutes.home: (context) => const HomePage(),
      },

      // Initial route
      initialRoute: AppRoutes.login,
    );
  }
}

/// ALTERNATIVE APPROACH: MultiBlocProvider
/// 
/// If you have multiple Cubits, use MultiBlocProvider:
/// 
/// MultiBlocProvider(
///   providers: [
///     BlocProvider<LoginCubit>(
///       create: (context) => LoginCubit(authRepository: authRepository),
///     ),
///     BlocProvider<SignupCubit>(
///       create: (context) => SignupCubit(authRepository: authRepository),
///     ),
///   ],
///   child: MaterialApp(...),
/// )
/// 
/// This provides all Cubits to the entire app.
