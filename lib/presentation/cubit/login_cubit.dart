import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'login_state.dart';

/// PRESENTATION LAYER - LoginCubit
/// 
/// WHAT: Manages login logic and state
/// WHY: Separates business logic from UI (UI is "dumb", Cubit is "smart")
/// 
/// Key Concepts:
/// 1. Cubit extends BlocBase: Provides state management
/// 2. emit(): Changes state (triggers UI rebuild)
/// 3. Repository: Gets data (Cubit doesn't know HOW, just WHAT)
/// 
/// Architecture Flow:
/// UI (LoginPage) → Cubit.login() → Repository.login() → API → back to Cubit → UI updates
/// 
/// Why NOT call repository directly from UI?
/// - UI would have business logic (bad separation)
/// - Hard to test UI
/// - Can't reuse logic in other screens
/// - No centralized state management
/// 
/// Why Unified Repository?
/// - Simpler: LoginCubit only depends on one interface
/// - Flexible: Parent (main.dart) decides which implementation to inject
/// - Testable: Can inject mock repository easily
/// - Maintainable: Implementation can be composite (delegates to specific repos)
/// 
/// The AuthRepository interface provides a unified contract, while the
/// implementation (AuthRepositoryImpl) can delegate to specific repositories
/// (EmailAuthRepository, GoogleAuthRepository) internally. This gives us:
/// - Simple interface for LoginCubit
/// - Separation of concerns in implementation
/// - Easy to test and maintain
/// 
/// Common Beginner Mistakes:
/// 1. ❌ Calling repository in UI: loginButton.onPressed(() => repository.login())
/// 2. ❌ Using setState in Cubit: setState(() { ... }) - NO! Use emit()
/// 3. ❌ Mutating state: state.email = "new" - NO! States are immutable
/// 4. ❌ Not handling errors: try/catch is essential
/// 5. ❌ Forgetting Equatable: States won't compare correctly

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  /// Constructor: Inject unified repository (dependency injection)
  /// 
  /// Why inject? Easy to test (can pass mock repository)
  /// Why unified? Simpler interface - parent decides which implementation to inject
  /// The implementation can be composite (delegates to specific repos) or mock
  LoginCubit({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(const LoginInitial());

  /// Login method: Called by UI when user taps login button
  /// 
  /// Steps:
  /// 1. Validate input
  /// 2. Emit Loading state (UI shows spinner)
  /// 3. Call repository (async operation)
  /// 4. On success: Emit Success state
  /// 5. On error: Emit Error state
  Future<void> login({
    required String email,
    required String password,
  }) async {
    // Step 1: Validate input
    final emailError = Validators.validateEmail(email);
    final passwordError = Validators.validatePassword(password);

    if (emailError != null || passwordError != null) {
      // Validation failed - emit error with validation message
      emit(LoginError(
        emailError ?? passwordError ?? 'Please check your input',
      ));
      return;
    }

    // Step 2: Emit loading state (UI will show loading indicator)
    emit(const LoginLoading(isGoogle: false));

    try {
      // Step 3: Call unified auth repository (this is async, takes time)
      // The repository implementation decides how to handle this (delegates to EmailAuthRepository)
      final user = await _authRepository.login(
        email: email,
        password: password,
      );

      // Step 4: Success! Emit success state with user data
      emit(LoginSuccess(user));
    } catch (e) {
      // Step 5: Error occurred, emit error state
      // In real app, you might want to parse error and show user-friendly message
      emit(LoginError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// Google login (social)
  ///
  /// Uses unified auth repository. The implementation (AuthRepositoryImpl)
  /// delegates to GoogleAuthRepository internally, maintaining separation
  /// while providing a simple interface.
  Future<void> loginWithGoogle() async {
    emit(const LoginLoading(isGoogle: true));
    try {
      // Call unified auth repository
      // The repository implementation decides how to handle this (delegates to GoogleAuthRepository)
      final user = await _authRepository.loginWithGoogle();
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// Reset to initial state (useful for clearing errors, going back to form)
  void reset() {
    emit(const LoginInitial());
  }
}

