import '../../domain/entities/user.dart';
import '../../domain/repositories/google_auth_repository.dart';
import '../models/user_model.dart';
import '../services/google_auth_api_service.dart';

/// DATA LAYER - GoogleAuthRepositoryImpl
/// 
/// WHAT: Implements Google OAuth authentication repository
/// WHY: Separated implementation for Google auth (Single Responsibility)
/// 
/// Architecture Pattern: Repository Implementation
/// 
/// Key Responsibilities:
/// 1. Call Google OAuth API service
/// 2. Convert UserModel → User (Entity)
/// 3. Handle errors and map them appropriately
/// 
/// Flow:
/// Cubit calls: googleAuthRepository.loginWithGoogle()
/// ↓
/// This class: calls googleAuthApiService.loginWithGoogle()
/// ↓
/// GoogleAuthApiService: returns UserModel (data format)
/// ↓
/// This class: converts UserModel → User (domain format)
/// ↓
/// Returns: User entity to Cubit

class GoogleAuthRepositoryImpl implements GoogleAuthRepository {
  final GoogleAuthApiService _googleApiService;

  /// Constructor: Inject service (dependency injection)
  /// 
  /// Why inject? Makes testing easy (can pass mock service)
  GoogleAuthRepositoryImpl({GoogleAuthApiService? googleAuthApiService})
      : _googleApiService =
            googleAuthApiService ?? GoogleAuthApiService();

  @override
  Future<User> loginWithGoogle() async {
    try {
      // Call Google API service (data layer)
      final UserModel userModel = await _googleApiService.loginWithGoogle();

      // Convert Model → Entity (data → domain)
      // Why convert? Domain layer shouldn't know about Models
      // Domain only works with Entities
      return userModel.toEntity();
    } catch (e) {
      // Re-throw with context (in real app, might map API errors to domain errors)
      throw Exception('Google login failed: ${e.toString()}');
    }
  }
}

