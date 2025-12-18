import 'package:flutter_test/flutter_test.dart';
import 'package:dummy_auth/data/services/google_auth_api_service.dart';
import 'package:dummy_auth/data/models/user_model.dart';

/// UNIT TESTS - GoogleAuthApiService
/// 
/// WHAT: Tests for the Google OAuth authentication API service
/// WHY: Ensures the service correctly simulates Google login
/// 
/// Test Coverage:
/// ✅ Successful Google login
/// ✅ Returns correct user data
/// ✅ Network delay simulation
/// ✅ Always succeeds (as per design)
/// 
/// Note: This is a fake service, so it always succeeds.
/// In a real app, you'd test success/failure scenarios.

void main() {
  group('GoogleAuthApiService', () {
    late GoogleAuthApiService googleAuthApiService;

    setUp(() {
      googleAuthApiService = GoogleAuthApiService();
    });

    group('loginWithGoogle', () {
      test(
        'should return UserModel with Google user data',
        () async {
          // Act
          final result = await googleAuthApiService.loginWithGoogle();

          // Assert
          expect(result, isA<UserModel>());
          expect(result.id, 'google-1');
          expect(result.email, 'google.user@example.com');
          expect(result.name, 'Google User');
        },
      );

      test(
        'should always succeed (fake service design)',
        () async {
          // Act & Assert: Should not throw
          expect(
            () => googleAuthApiService.loginWithGoogle(),
            returnsNormally,
          );

          final user = await googleAuthApiService.loginWithGoogle();
          expect(user, isNotNull);
        },
      );

      test(
        'should simulate network delay (takes approximately 2 seconds)',
        () async {
          // Arrange
          const expectedDelay = Duration(seconds: 2);
          const tolerance = Duration(milliseconds: 500);

          // Act
          final stopwatch = Stopwatch()..start();
          await googleAuthApiService.loginWithGoogle();
          stopwatch.stop();

          // Assert
          final elapsed = stopwatch.elapsed;
          expect(
            elapsed,
            greaterThanOrEqualTo(expectedDelay - tolerance),
          );
          expect(
            elapsed,
            lessThanOrEqualTo(expectedDelay + tolerance),
          );
        },
      );

      test(
        'should return consistent user data on multiple calls',
        () async {
          // Act: Call multiple times
          final user1 = await googleAuthApiService.loginWithGoogle();
          final user2 = await googleAuthApiService.loginWithGoogle();

          // Assert: Should return same data
          expect(user1.id, user2.id);
          expect(user1.email, user2.email);
          expect(user1.name, user2.name);
        },
      );
    });
  });
}

