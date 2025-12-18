import 'package:flutter_test/flutter_test.dart';
import 'package:dummy_auth/data/services/auth_api_service.dart';
import 'package:dummy_auth/data/models/user_model.dart';

/// UNIT TESTS - AuthApiService
/// 
/// WHAT: Tests for the email/password authentication API service
/// WHY: Ensures the service correctly handles valid/invalid credentials
/// 
/// Test Coverage:
/// ✅ Successful login with valid credentials
/// ✅ Failed login with invalid email
/// ✅ Failed login with invalid password
/// ✅ Failed login with both invalid
/// ✅ Network delay simulation (timing test)
/// 
/// Key Testing Concepts:
/// - test(): Defines a single test case
/// - expect(): Asserts expected behavior
/// - throwsException: Verifies exceptions are thrown
/// - Future matchers: For async operations

void main() {
  group('AuthApiService', () {
    late AuthApiService authApiService;

    // setUp: Runs before each test
    // Why? Ensures each test starts with a fresh instance
    setUp(() {
      authApiService = AuthApiService();
    });

    group('login', () {
      test(
        'should return UserModel when credentials are valid',
        () async {
          // Arrange: Set up test data
          const email = 'test@example.com';
          const password = 'password123';

          // Act: Call the method
          final result = await authApiService.login(
            email: email,
            password: password,
          );

          // Assert: Verify the result
          expect(result, isA<UserModel>());
          expect(result.id, '1');
          expect(result.email, email);
          expect(result.name, 'Test User');
        },
      );

      test(
        'should throw Exception when email is invalid',
        () async {
          // Arrange
          const email = 'wrong@example.com';
          const password = 'password123';

          // Act & Assert: Expect exception to be thrown
          expect(
            () => authApiService.login(email: email, password: password),
            throwsException,
          );

          // Verify the exception message
          try {
            await authApiService.login(email: email, password: password);
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e, isA<Exception>());
            expect(e.toString(), contains('Invalid email or password'));
          }
        },
      );

      test(
        'should throw Exception when password is invalid',
        () async {
          // Arrange
          const email = 'test@example.com';
          const password = 'wrongpassword';

          // Act & Assert
          expect(
            () => authApiService.login(email: email, password: password),
            throwsException,
          );
        },
      );

      test(
        'should throw Exception when both email and password are invalid',
        () async {
          // Arrange
          const email = 'wrong@example.com';
          const password = 'wrongpassword';

          // Act & Assert
          expect(
            () => authApiService.login(email: email, password: password),
            throwsException,
          );
        },
      );

      test(
        'should simulate network delay (takes approximately 2 seconds)',
        () async {
          // Arrange
          const email = 'test@example.com';
          const password = 'password123';
          const expectedDelay = Duration(seconds: 2);
          const tolerance = Duration(milliseconds: 500); // Allow 500ms tolerance

          // Act: Measure execution time
          final stopwatch = Stopwatch()..start();
          await authApiService.login(email: email, password: password);
          stopwatch.stop();

          // Assert: Verify delay is approximately 2 seconds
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
        'should return UserModel with correct email when login succeeds',
        () async {
          // Arrange
          const email = 'test@example.com';
          const password = 'password123';

          // Act
          final user = await authApiService.login(
            email: email,
            password: password,
          );

          // Assert: Verify email is preserved
          expect(user.email, equals(email));
        },
      );
    });
  });
}

