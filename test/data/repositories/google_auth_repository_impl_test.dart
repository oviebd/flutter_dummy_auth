import 'package:flutter_test/flutter_test.dart';
import 'package:dummy_auth/data/repositories/google_auth_repository_impl.dart';
import 'package:dummy_auth/data/services/google_auth_api_service.dart';
import 'package:dummy_auth/data/models/user_model.dart';
import 'package:dummy_auth/domain/entities/user.dart';

/// UNIT TESTS - GoogleAuthRepositoryImpl
/// 
/// WHAT: Tests for the Google OAuth authentication repository
/// WHY: Ensures repository correctly converts models to entities and handles errors
/// 
/// Key Testing Concepts:
/// - Mocking: We create fake services to test repository in isolation
/// - Dependency Injection: Repository receives services (easy to mock)
/// - Model → Entity conversion: Verify data transformation
/// - Error handling: Ensure errors are properly propagated
/// 
/// Test Coverage:
/// ✅ Successful Google login
/// ✅ Failed Google login (error handling)
/// ✅ Model to Entity conversion
/// ✅ Error propagation

/// Manual Mock for GoogleAuthApiService
class MockGoogleAuthApiService extends GoogleAuthApiService {
  UserModel? _mockUser;
  Exception? _mockException;
  bool _shouldDelay = true;

  void setSuccessResponse(UserModel user) {
    _mockUser = user;
    _mockException = null;
  }

  void setFailureResponse(Exception exception) {
    _mockUser = null;
    _mockException = exception;
  }

  void setDelay(bool shouldDelay) {
    _shouldDelay = shouldDelay;
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    if (_shouldDelay) {
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (_mockException != null) {
      throw _mockException!;
    }

    if (_mockUser != null) {
      return _mockUser!;
    }

    // Default behavior: use real implementation
    return super.loginWithGoogle();
  }
}

void main() {
  group('GoogleAuthRepositoryImpl', () {
    late GoogleAuthRepositoryImpl repository;
    late MockGoogleAuthApiService mockGoogleAuthApiService;

    setUp(() {
      // Create mock
      mockGoogleAuthApiService = MockGoogleAuthApiService();
      
      // Disable delay for faster tests
      mockGoogleAuthApiService.setDelay(false);

      // Create repository with mocked service
      repository = GoogleAuthRepositoryImpl(
        googleAuthApiService: mockGoogleAuthApiService,
      );
    });

    group('loginWithGoogle', () {
      test(
        'should return User entity when Google login succeeds',
        () async {
          // Arrange
          const mockUserModel = UserModel(
            id: 'google-1',
            email: 'google.user@example.com',
            name: 'Google User',
          );
          mockGoogleAuthApiService.setSuccessResponse(mockUserModel);

          // Act
          final result = await repository.loginWithGoogle();

          // Assert
          expect(result, isA<User>());
          expect(result.id, 'google-1');
          expect(result.email, 'google.user@example.com');
          expect(result.name, 'Google User');
        },
      );

      test(
        'should convert UserModel to User entity correctly',
        () async {
          // Arrange
          const mockUserModel = UserModel(
            id: 'google-999',
            email: 'test.google@example.com',
            name: 'Test Google User',
          );
          mockGoogleAuthApiService.setSuccessResponse(mockUserModel);

          // Act
          final user = await repository.loginWithGoogle();

          // Assert: Verify conversion
          expect(user.id, mockUserModel.id);
          expect(user.email, mockUserModel.email);
          expect(user.name, mockUserModel.name);
          expect(user, isA<User>());
          expect(user, isNot(isA<UserModel>()));
        },
      );

      test(
        'should throw Exception when Google login fails',
        () async {
          // Arrange
          mockGoogleAuthApiService.setFailureResponse(
            Exception('Google authentication failed'),
          );

          // Act & Assert
          expect(
            () => repository.loginWithGoogle(),
            throwsException,
          );

          // Verify error message
          try {
            await repository.loginWithGoogle();
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e, isA<Exception>());
            expect(e.toString(), contains('Google login failed'));
          }
        },
      );

      test(
        'should propagate error from Google API service',
        () async {
          // Arrange
          const errorMessage = 'OAuth error';
          mockGoogleAuthApiService.setFailureResponse(
            Exception(errorMessage),
          );

          // Act & Assert
          try {
            await repository.loginWithGoogle();
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e.toString(), contains('Google login failed'));
            expect(e.toString(), contains(errorMessage));
          }
        },
      );
    });

    group('Integration with real service', () {
      test(
        'should work with real GoogleAuthApiService when no mock is provided',
        () async {
          // Arrange
          final realRepository = GoogleAuthRepositoryImpl();

          // Act
          final user = await realRepository.loginWithGoogle();

          // Assert
          expect(user, isA<User>());
          expect(user.email, 'google.user@example.com');
        },
        timeout: const Timeout(Duration(seconds: 5)),
      );
    });
  });
}

