import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/email_auth_repository.dart';
import '../../domain/repositories/google_auth_repository.dart';

/// DATA LAYER - AuthRepositoryImpl (Composite Implementation)
/// 
/// WHAT: Unified implementation that delegates to specific repositories
/// WHY: Provides a single repository for LoginCubit while maintaining separation
/// 
/// Architecture Pattern: Composite/Facade Pattern
/// 
/// Key Responsibilities:
/// 1. Implements unified AuthRepository interface
/// 2. Delegates email/password login to EmailAuthRepository
/// 3. Delegates Google login to GoogleAuthRepository
/// 4. Acts as a facade - LoginCubit sees one interface, but implementation is separated
/// 
/// Benefits:
/// - LoginCubit only needs one repository (simpler)
/// - Parent decides which implementation to inject
/// - Can easily swap implementations (composite, mock, etc.)
/// - Maintains separation: specific repos still exist for granular control
/// 
/// Flow:
/// LoginCubit calls: authRepository.login(...)
/// ↓
/// This class: delegates to emailAuthRepository.login(...)
/// ↓
/// EmailAuthRepositoryImpl: handles email/password auth
/// 
/// LoginCubit calls: authRepository.loginWithGoogle()
/// ↓
/// This class: delegates to googleAuthRepository.loginWithGoogle()
/// ↓
/// GoogleAuthRepositoryImpl: handles Google OAuth

class AuthRepositoryImpl implements AuthRepository {
  final EmailAuthRepository _emailAuthRepository;
  final GoogleAuthRepository _googleAuthRepository;

  /// Constructor: Inject specific repositories (dependency injection)
  /// 
  /// Why inject? Makes testing easy (can pass mock repositories)
  /// Why composite? Provides unified interface while maintaining separation
  AuthRepositoryImpl({
    required EmailAuthRepository emailAuthRepository,
    required GoogleAuthRepository googleAuthRepository,
  })  : _emailAuthRepository = emailAuthRepository,
        _googleAuthRepository = googleAuthRepository;

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    // Delegate to email auth repository
    return _emailAuthRepository.login(
      email: email,
      password: password,
    );
  }

  @override
  Future<User> loginWithGoogle() async {
    // Delegate to Google auth repository
    return _googleAuthRepository.loginWithGoogle();
  }
}

