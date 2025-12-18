import '../entities/user.dart';

/// DOMAIN LAYER - EmailAuthRepository Interface
/// 
/// WHAT: Defines email/password authentication operations
/// WHY: Separated from Google auth to follow Single Responsibility Principle
/// 
/// Benefits of Separation:
/// 1. Single Responsibility: Each repository handles one auth method
/// 2. Interface Segregation: Clients only depend on what they need
/// 3. Easier Testing: Can test email auth independently
/// 4. Better Maintainability: Changes to Google auth don't affect email auth
/// 5. Scalability: Easy to add more auth methods (Apple, Facebook, etc.)
/// 
/// Architecture Pattern: Repository Pattern with Interface Segregation

abstract class EmailAuthRepository {
  /// Login with email and password
  /// Returns User on success, throws exception on failure
  /// 
  /// Why Future? Because network calls are asynchronous
  /// Why throws? Because errors are exceptional cases
  Future<User> login({
    required String email,
    required String password,
  });
  
  /// Future methods we can add:
  /// - Future<User> signup({required String email, required String password, required String name})
  /// - Future<void> resetPassword({required String email})
  /// - Future<void> changePassword({required String oldPassword, required String newPassword})
}

