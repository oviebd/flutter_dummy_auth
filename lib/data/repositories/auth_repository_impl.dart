import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../services/auth_api_service.dart';

/// DATA LAYER - AuthRepositoryImpl
/// 
/// WHAT: Implements the AuthRepository interface from domain layer
/// WHY: This is where we connect domain (what we need) to data (how we get it)
/// 
/// Architecture Pattern: Repository Implementation
/// 
/// Key Responsibilities:
/// 1. Call API service to get data
/// 2. Convert Model → Entity (data layer → domain layer)
/// 3. Handle errors and map them appropriately
/// 
/// Why "Impl"? It's the implementation of the abstract repository
/// 
/// Flow:
/// Cubit calls: repository.login(email, password)
/// ↓
/// This class: calls apiService.login(email, password)
/// ↓
/// ApiService: returns UserModel (data format)
/// ↓
/// This class: converts UserModel → User (domain format)
/// ↓
/// Returns: User entity to Cubit

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;

  /// Why constructor injection? Makes testing easy (can pass mock service)
  AuthRepositoryImpl({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService();

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      // Call API service (data layer)
      final UserModel userModel = await _apiService.login(
        email: email,
        password: password,
      );

      // Convert Model → Entity (data → domain)
      // Why convert? Domain layer shouldn't know about Models
      // Domain only works with Entities
      return userModel.toEntity();
    } catch (e) {
      // Re-throw with context (in real app, might map API errors to domain errors)
      throw Exception('Login failed: ${e.toString()}');
    }
  }
}

