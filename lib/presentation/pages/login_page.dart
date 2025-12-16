import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/primary_button.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';

/// PRESENTATION LAYER - LoginPage
/// 
/// WHAT: The login screen UI
/// WHY: This is what users see and interact with
/// 
/// Key Concepts:
/// 1. BlocBuilder: Rebuilds UI when state changes
/// 2. BlocListener: Reacts to state changes (navigation, snackbars)
/// 3. UI is "dumb": Just displays state, doesn't contain business logic
/// 
/// When to use BlocBuilder vs BlocListener?
/// - BlocBuilder: For UI that changes based on state (show/hide widgets)
/// - BlocListener: For side effects (navigation, show snackbar, analytics)
/// 
/// Architecture:
/// User taps button → Cubit.login() → State changes → BlocBuilder rebuilds → UI updates

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Form key for validation
  final _formKey = GlobalKey<FormState>();
  
  // Controllers for text fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    // Clean up controllers to prevent memory leaks
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    // Validate form
    if (_formKey.currentState!.validate()) {
      // Get Cubit and call login
      context.read<LoginCubit>().login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<LoginCubit, LoginState>(
          // BlocListener: Reacts to state changes (side effects)
          // Use for: Navigation, snackbars, dialogs
          listener: (context, state) {
            if (state is LoginSuccess) {
              // Navigate to home on success
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.home,
              );
            } else if (state is LoginError) {
              // Show error snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<LoginCubit, LoginState>(
            // BlocBuilder: Rebuilds UI when state changes
            // Use for: Showing/hiding widgets, changing colors, etc.
            builder: (context, state) {
              final isLoading = state is LoginLoading;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 80),
                      
                      // App Logo/Title
                      const Icon(
                        Icons.lock_outline,
                        size: 80,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to continue',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      // Email Field
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          hintText: 'Enter your email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        // Real-time validation
                        validator: (value) => Validators.validateEmail(value),
                        // Disable when loading
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 16),

                      // Password Field
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        // Real-time validation
                        validator: (value) =>
                            Validators.validatePassword(value),
                        // Disable when loading
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: 24),

                      // Login Button
                      PrimaryButton(
                        text: 'Login',
                        onPressed: _handleLogin,
                        isLoading: isLoading,
                      ),
                      const SizedBox(height: 16),

                      // Helper Text
                      Text(
                        'Demo: test@example.com / password123',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

