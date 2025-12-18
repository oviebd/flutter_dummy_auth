import 'package:flutter_test/flutter_test.dart';
import 'package:dummy_auth/data/repositories/email_auth_repository_impl.dart';
import 'package:dummy_auth/data/services/auth_api_service.dart';
import 'package:dummy_auth/data/models/user_model.dart';
import 'package:dummy_auth/domain/entities/user.dart';

/// UNIT TESTS - EmailAuthRepositoryImpl
/// 
/// WHAT: Tests for the email/password authentication repository
/// WHY: Ensures repository correctly converts models to entities and handles errors
/// 
/// Key Testing Concepts:
/// - Mocking: We create fake services to test repository in isolation
/// - Dependency Injection: Repository receives services (easy to mock)
/// - Model → Entity conversion: Verify data transformation
/// - Error handling: Ensure errors are properly propagated
/// 
/// Test Coverage:
/// ✅ Successful email/password login
/// ✅ Failed email/password login (error handling)
/// ✅ Model to Entity conversion
/// ✅ Error propagation

/// Manual Mock for AuthApiService
/// 
/// Why manual mock? No code generation needed, easier to understand
/// In production, you might use mockito with @GenerateMocks annotation
class MockAuthApiService extends AuthApiService {
  UserModel? _mockUser;
  Exception? _mockException;
  bool _shouldDelay = true;

  // Configure mock behavior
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
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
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
    return super.login(email: email, password: password);
  }
}

void main() {
  group('EmailAuthRepositoryImpl', () {
    late EmailAuthRepositoryImpl repository;
    late MockAuthApiService mockAuthApiService;

    setUp(() {
      // Create mock
      mockAuthApiService = MockAuthApiService();
      
      // Disable delay for faster tests
      mockAuthApiService.setDelay(false);

      // Create repository with mocked service
      repository = EmailAuthRepositoryImpl(
        apiService: mockAuthApiService,
      );
    });

    group('login (email/password)', () {
      test(
        'should return User entity when login succeeds',
        () async {
          // Arrange: Configure mock to return success
          const mockUserModel = UserModel(
            id: '1',
            email: 'test@example.com',
            name: 'Test User',
          );
          mockAuthApiService.setSuccessResponse(mockUserModel);

          // Act
          final result = await repository.login(
            email: 'test@example.com',
            password: 'password123',
          );

          // Assert: Verify it's a User entity (not UserModel)
          expect(result, isA<User>());
          expect(result.id, '1');
          expect(result.email, 'test@example.com');
          expect(result.name, 'Test User');
        },
      );

      test(
        'should convert UserModel to User entity correctly',
        () async {
          // Arrange
          const mockUserModel = UserModel(
            id: '123',
            email: 'user@test.com',
            name: 'John Doe',
          );
          mockAuthApiService.setSuccessResponse(mockUserModel);

          // Act
          final user = await repository.login(
            email: 'user@test.com',
            password: 'password123',
          );

          // Assert: Verify conversion
          expect(user.id, mockUserModel.id);
          expect(user.email, mockUserModel.email);
          expect(user.name, mockUserModel.name);
          // Verify it's an entity, not a model
          expect(user, isA<User>());
          expect(user, isNot(isA<UserModel>()));
        },
      );

      test(
        'should throw Exception when login fails',
        () async {
          // Arrange: Configure mock to throw error
          mockAuthApiService.setFailureResponse(
            Exception('Invalid credentials'),
          );

          // Act & Assert
          expect(
            () => repository.login(
              email: 'wrong@example.com',
              password: 'wrongpassword',
            ),
            throwsException,
          );

          // Verify error message
          try {
            await repository.login(
              email: 'wrong@example.com',
              password: 'wrongpassword',
            );
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e, isA<Exception>());
            expect(e.toString(), contains('Email login failed'));
          }
        },
      );

      test(
        'should propagate error from API service',
        () async {
          // Arrange
          const errorMessage = 'Network error';
          mockAuthApiService.setFailureResponse(
            Exception(errorMessage),
          );

          // Act & Assert
          try {
            await repository.login(
              email: 'test@example.com',
              password: 'password123',
            );
            fail('Should have thrown an exception');
          } catch (e) {
            expect(e.toString(), contains('Email login failed'));
            expect(e.toString(), contains(errorMessage));
          }
        },
      );
    });

    group('Integration with real service', () {
      test(
        'should work with real AuthApiService when no mock is provided',
        () async {
          // Arrange: Create repository with real service
          final realRepository = EmailAuthRepositoryImpl();

          // Act: Use valid credentials
          final user = await realRepository.login(
            email: 'test@example.com',
            password: 'password123',
          );

          // Assert
          expect(user, isA<User>());
          expect(user.email, 'test@example.com');
        },
        timeout: const Timeout(Duration(seconds: 5)), // Real service has delay
      );
    });
  });
}

