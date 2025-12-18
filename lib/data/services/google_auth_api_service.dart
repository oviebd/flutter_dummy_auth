import '../models/user_model.dart';

/// DATA LAYER - GoogleAuthApiService
///
/// WHAT: Simulates a Google OAuth login
/// WHY: Demonstrates using multiple services with the same repository
///
/// This mimics the external Google sign-in flow without real SDK calls.
class GoogleAuthApiService {
  static const Duration _networkDelay = Duration(seconds: 2);

  /// Fake Google login
  ///
  /// Always succeeds and returns a demo Google user.
  Future<UserModel> loginWithGoogle() async {
    await Future.delayed(_networkDelay);
    return const UserModel(
      id: 'google-1',
      email: 'google.user@example.com',
      name: 'Google User',
    );
  }
}


