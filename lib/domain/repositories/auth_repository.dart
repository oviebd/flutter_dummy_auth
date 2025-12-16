import '../entities/user.dart';

/// DOMAIN LAYER - AuthRepository Interface (Contract)
/// 
/// WHAT: Defines WHAT authentication operations we need
/// WHY: Domain doesn't care HOW it's implemented (API, database, mock, etc.)
/// 
/// Architecture Pattern: Repository Pattern
/// 
/// Benefits:
/// 1. Domain layer doesn't depend on data layer (dependency inversion)
/// 2. Easy to swap implementations (mock for testing, real API for production)
/// 3. Single source of truth for authentication logic
/// 
/// Flow Diagram:
/// UI → Cubit → Repository (this interface) → RepositoryImpl → API Service
/// 
/// The Cubit only knows about this interface, not the implementation!
/// This makes testing easy: we can create a FakeRepository for tests.

abstract class AuthRepository {
  /// Login with email and password
  /// Returns User on success, throws exception on failure
  /// 
  /// Why Future? Because network calls are asynchronous
  /// Why throws? Because errors are exceptional cases
  Future<User> login({
    required String email,
    required String password,
  });
  
  /// Future methods we'll add later:
  /// - Future<User> signup({required String email, required String password, required String name})
  /// - Future<void> logout()
  /// - Future<User?> getCurrentUser()
}

