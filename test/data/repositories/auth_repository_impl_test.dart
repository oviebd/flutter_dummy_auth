import 'package:flutter_test/flutter_test.dart';
import 'package:dummy_auth/data/repositories/auth_repository_impl.dart';
import 'package:dummy_auth/data/repositories/email_auth_repository_impl.dart';
import 'package:dummy_auth/data/repositories/google_auth_repository_impl.dart';
import 'package:dummy_auth/domain/repositories/email_auth_repository.dart';
import 'package:dummy_auth/domain/repositories/google_auth_repository.dart';
import 'package:dummy_auth/domain/entities/user.dart';
import 'package:dummy_auth/data/models/user_model.dart';
import 'package:dummy_auth/data/services/auth_api_service.dart';
import 'package:dummy_auth/data/services/google_auth_api_service.dart';

/// UNIT TESTS - AuthRepositoryImpl (Composite)
/// 
/// WHAT: Tests for the composite repository that delegates to specific repositories
/// WHY: Ensures the composite correctly delegates to EmailAuthRepository and GoogleAuthRepository
/// 
/// Key Testing Concepts:
/// - Composite Pattern: Tests that delegation works correctly
/// - Integration: Tests that composite works with real specific repositories
/// - Mocking: Can test with mocked specific repositories
/// 
/// Test Coverage:
/// ✅ Successful email/password login (delegates to EmailAuthRepository)
/// ✅ Successful Google login (delegates to GoogleAuthRepository)
/// ✅ Error handling from email auth
/// ✅ Error handling from Google auth

/// Manual Mock for EmailAuthRepository
class MockEmailAuthRepository implements EmailAuthRepository {
  User? _mockUser;
  Exception? _mockException;

  void setSuccessResponse(User user) {
    _mockUser = user;
    _mockException = null;
  }

  void setFailureResponse(Exception exception) {
    _mockUser = null;
    _mockException = exception;
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    if (_mockException != null) {
      throw _mockException!;
    }
    if (_mockUser != null) {
      return _mockUser!;
    }
    throw Exception('Mock not configured');
  }
}

/// Manual Mock for GoogleAuthRepository
class MockGoogleAuthRepository implements GoogleAuthRepository {
  User? _mockUser;
  Exception? _mockException;

  void setSuccessResponse(User user) {
    _mockUser = user;
    _mockException = null;
  }

  void setFailureResponse(Exception exception) {
    _mockUser = null;
    _mockException = exception;
  }

  @override
  Future<User> loginWithGoogle() async {
    if (_mockException != null) {
      throw _mockException!;
    }
    if (_mockUser != null) {
      return _mockUser!;
    }
    throw Exception('Mock not configured');
  }
}

void main() {
  group('AuthRepositoryImpl (Composite)', () {
    late AuthRepositoryImpl compositeRepository;
    late MockEmailAuthRepository mockEmailAuthRepository;
    late MockGoogleAuthRepository mockGoogleAuthRepository;

    setUp(() {
      // Create mocks
      mockEmailAuthRepository = MockEmailAuthRepository();
      mockGoogleAuthRepository = MockGoogleAuthRepository();

      // Create composite with mocked repositories
      compositeRepository = AuthRepositoryImpl(
        emailAuthRepository: mockEmailAuthRepository,
        googleAuthRepository: mockGoogleAuthRepository,
      );
    });

    group('login (email/password)', () {
      test(
        'should delegate to EmailAuthRepository and return User',
        () async {
          // Arrange
          const mockUser = User(
            id: '1',
            email: 'test@example.com',
            name: 'Test User',
          );
          mockEmailAuthRepository.setSuccessResponse(mockUser);

          // Act
          final result = await compositeRepository.login(
            email: 'test@example.com',
            password: 'password123',
          );

          // Assert
          expect(result, isA<User>());
          expect(result.id, '1');
          expect(result.email, 'test@example.com');
          expect(result.name, 'Test User');
        },
      );

      test(
        'should propagate error from EmailAuthRepository',
        () async {
          // Arrange
          mockEmailAuthRepository.setFailureResponse(
            Exception('Invalid credentials'),
          );

          // Act & Assert
          expect(
            () => compositeRepository.login(
              email: 'wrong@example.com',
              password: 'wrongpassword',
            ),
            throwsException,
          );

          try {
            await compositeRepository.login(
              email: 'wrong@example.com',
              password: 'wrongpassword',
            );
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e, isA<Exception>());
            expect(e.toString(), contains('Invalid credentials'));
          }
        },
      );
    });

    group('loginWithGoogle', () {
      test(
        'should delegate to GoogleAuthRepository and return User',
        () async {
          // Arrange
          const mockUser = User(
            id: 'google-1',
            email: 'google.user@example.com',
            name: 'Google User',
          );
          mockGoogleAuthRepository.setSuccessResponse(mockUser);

          // Act
          final result = await compositeRepository.loginWithGoogle();

          // Assert
          expect(result, isA<User>());
          expect(result.id, 'google-1');
          expect(result.email, 'google.user@example.com');
          expect(result.name, 'Google User');
        },
      );

      test(
        'should propagate error from GoogleAuthRepository',
        () async {
          // Arrange
          mockGoogleAuthRepository.setFailureResponse(
            Exception('Google authentication failed'),
          );

          // Act & Assert
          expect(
            () => compositeRepository.loginWithGoogle(),
            throwsException,
          );

          try {
            await compositeRepository.loginWithGoogle();
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e, isA<Exception>());
            expect(e.toString(), contains('Google authentication failed'));
          }
        },
      );
    });

    group('Integration with real repositories', () {
      test(
        'should work with real EmailAuthRepository and GoogleAuthRepository',
        () async {
          // Arrange: Create composite with real implementations
          final realEmailRepository = EmailAuthRepositoryImpl();
          final realGoogleRepository = GoogleAuthRepositoryImpl();
          final realComposite = AuthRepositoryImpl(
            emailAuthRepository: realEmailRepository,
            googleAuthRepository: realGoogleRepository,
          );

          // Act: Test email login
          final emailUser = await realComposite.login(
            email: 'test@example.com',
            password: 'password123',
          );

          // Assert
          expect(emailUser, isA<User>());
          expect(emailUser.email, 'test@example.com');

          // Act: Test Google login
          final googleUser = await realComposite.loginWithGoogle();

          // Assert
          expect(googleUser, isA<User>());
          expect(googleUser.email, 'google.user@example.com');
        },
        timeout: const Timeout(Duration(seconds: 10)), // Real services have delay
      );
    });
  });
}

