import '../entities/user.dart';

/// DOMAIN LAYER - AuthRepository Interface (Unified Contract)
/// 
/// WHAT: Unified interface for all authentication methods
/// WHY: Provides a single abstraction for LoginCubit while maintaining separation
/// 
/// Architecture Pattern: Facade/Composite Pattern
/// 
/// Benefits:
/// 1. LoginCubit only depends on one interface (simpler)
/// 2. Parent (main.dart) decides which implementation to inject
/// 3. Can have composite implementation (delegates to specific repos)
/// 4. Can have mock implementation for testing
/// 5. Maintains separation: specific repos still exist for granular control
/// 
/// Flow:
/// LoginCubit → AuthRepository (this interface) → AuthRepositoryImpl (composite)
///                                                      ↓
///                                    EmailAuthRepository + GoogleAuthRepository
/// 
/// This is a facade that provides a unified interface while the implementation
/// can delegate to specific repositories internally.

abstract class AuthRepository {
  /// Login with email and password
  /// Returns User on success, throws exception on failure
  Future<User> login({
    required String email,
    required String password,
  });
  
  /// Login with Google OAuth
  /// Returns User on success, throws exception on failure
  Future<User> loginWithGoogle();
  
  /// Future methods we can add:
  /// - Future<User> signup({required String email, required String password, required String name})
  /// - Future<void> logout()
  /// - Future<User?> getCurrentUser()
}

