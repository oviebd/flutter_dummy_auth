import '../../domain/entities/user.dart';
import '../../domain/repositories/email_auth_repository.dart';
import '../models/user_model.dart';
import '../services/auth_api_service.dart';

/// DATA LAYER - EmailAuthRepositoryImpl
/// 
/// WHAT: Implements email/password authentication repository
/// WHY: Separated implementation for email auth (Single Responsibility)
/// 
/// Architecture Pattern: Repository Implementation
/// 
/// Key Responsibilities:
/// 1. Call email/password API service
/// 2. Convert UserModel → User (Entity)
/// 3. Handle errors and map them appropriately
/// 
/// Flow:
/// Cubit calls: emailAuthRepository.login(email, password)
/// ↓
/// This class: calls authApiService.login(email, password)
/// ↓
/// AuthApiService: returns UserModel (data format)
/// ↓
/// This class: converts UserModel → User (domain format)
/// ↓
/// Returns: User entity to Cubit

class EmailAuthRepositoryImpl implements EmailAuthRepository {
  final AuthApiService _apiService;

  /// Constructor: Inject service (dependency injection)
  /// 
  /// Why inject? Makes testing easy (can pass mock service)
  EmailAuthRepositoryImpl({AuthApiService? apiService})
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
      throw Exception('Email login failed: ${e.toString()}');
    }
  }
}

