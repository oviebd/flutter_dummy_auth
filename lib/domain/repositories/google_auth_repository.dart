import '../entities/user.dart';

/// DOMAIN LAYER - GoogleAuthRepository Interface
/// 
/// WHAT: Defines Google OAuth authentication operations
/// WHY: Separated from email auth to follow Single Responsibility Principle
/// 
/// Benefits of Separation:
/// 1. Single Responsibility: Each repository handles one auth method
/// 2. Interface Segregation: Clients only depend on what they need
/// 3. Easier Testing: Can test Google auth independently
/// 4. Better Maintainability: Changes to email auth don't affect Google auth
/// 5. Scalability: Easy to add more social auth (Apple, Facebook, etc.)
/// 
/// Architecture Pattern: Repository Pattern with Interface Segregation

abstract class GoogleAuthRepository {
  /// Login with Google OAuth
  /// Returns User on success, throws exception on failure
  /// 
  /// Why Future? Because OAuth flow is asynchronous
  /// Why throws? Because errors are exceptional cases
  Future<User> loginWithGoogle();
  
  /// Future methods we can add:
  /// - Future<void> logout()
  /// - Future<User?> getCurrentGoogleUser()
  /// - Future<void> revokeAccess()
}

