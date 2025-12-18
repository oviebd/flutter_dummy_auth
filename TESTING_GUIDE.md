# Unit Testing Guide

## 📋 Overview

This project includes comprehensive unit tests for the **Data Layer** (Services and Repositories). All tests follow Clean Architecture principles and demonstrate best practices for testing in Flutter.

## ✅ Test Results

**All 20 tests passing!** 🎉

- ✅ AuthApiService: 6 tests
- ✅ GoogleAuthApiService: 4 tests  
- ✅ AuthRepositoryImpl: 10 tests

## 📁 Test Structure

```
test/
└── data/
    ├── services/
    │   ├── auth_api_service_test.dart
    │   └── google_auth_api_service_test.dart
    └── repositories/
        └── auth_repository_impl_test.dart
```

## 🧪 What We Test

### 1. AuthApiService Tests

**File:** `test/data/services/auth_api_service_test.dart`

**What it tests:**
- ✅ Successful login with valid credentials
- ✅ Failed login with invalid email
- ✅ Failed login with invalid password
- ✅ Failed login with both invalid
- ✅ Network delay simulation (timing verification)
- ✅ Email preservation in response

**Key Concepts:**
- Direct testing of service (no mocks needed)
- Exception handling verification
- Async operation testing

### 2. GoogleAuthApiService Tests

**File:** `test/data/services/google_auth_api_service_test.dart`

**What it tests:**
- ✅ Successful Google login
- ✅ Always succeeds (by design)
- ✅ Network delay simulation
- ✅ Consistent data on multiple calls

**Key Concepts:**
- Testing fake service behavior
- Verifying consistent responses

### 3. AuthRepositoryImpl Tests

**File:** `test/data/repositories/auth_repository_impl_test.dart`

**What it tests:**
- ✅ Successful email/password login
- ✅ Model → Entity conversion
- ✅ Error handling and propagation
- ✅ Successful Google login
- ✅ Google login error handling
- ✅ Integration with real services

**Key Concepts:**
- **Mocking**: Using manual mocks to isolate repository
- **Dependency Injection**: Testing with injected dependencies
- **Model → Entity conversion**: Verifying data transformation
- **Error propagation**: Ensuring errors are properly handled

## 🔧 Testing Tools

### Dependencies Added

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: ^5.4.4        # For creating mocks (if needed)
  build_runner: ^2.4.8    # For code generation (if using @GenerateMocks)
```

### Manual Mocks vs Mockito

**We use Manual Mocks** (extending classes) because:
- ✅ No code generation needed
- ✅ Easier to understand for learning
- ✅ Full control over mock behavior
- ✅ No build_runner step required

**Mockito with @GenerateMocks** is better for:
- Complex mocking scenarios
- Large codebases
- When you need advanced features

## 📚 Key Testing Concepts

### 1. Arrange-Act-Assert Pattern

Every test follows this structure:

```dart
test('should do something', () async {
  // Arrange: Set up test data and mocks
  const email = 'test@example.com';
  const password = 'password123';
  
  // Act: Execute the code being tested
  final result = await service.login(email: email, password: password);
  
  // Assert: Verify the result
  expect(result, isA<UserModel>());
  expect(result.email, email);
});
```

### 2. Testing Async Operations

```dart
test('should handle async operations', () async {
  // Use async/await for Future operations
  final result = await service.login(...);
  expect(result, isNotNull);
});
```

### 3. Testing Exceptions

```dart
test('should throw exception on error', () {
  // Method 1: Using throwsException matcher
  expect(
    () => service.login(email: 'wrong', password: 'wrong'),
    throwsException,
  );
  
  // Method 2: Using try-catch for detailed verification
  try {
    await service.login(email: 'wrong', password: 'wrong');
    fail('Should have thrown an exception');
  } catch (e) {
    expect(e, isA<Exception>());
    expect(e.toString(), contains('Invalid'));
  }
});
```

### 4. Mocking Services

**Manual Mock Example:**

```dart
class MockAuthApiService extends AuthApiService {
  UserModel? _mockUser;
  Exception? _mockException;
  
  void setSuccessResponse(UserModel user) {
    _mockUser = user;
    _mockException = null;
  }
  
  void setFailureResponse(Exception exception) {
    _mockException = exception;
    _mockUser = null;
  }
  
  @override
  Future<UserModel> login({...}) async {
    if (_mockException != null) throw _mockException!;
    if (_mockUser != null) return _mockUser!;
    return super.login(...); // Fallback to real implementation
  }
}
```

**Usage in Tests:**

```dart
setUp(() {
  mockService = MockAuthApiService();
  mockService.setSuccessResponse(mockUser);
  repository = AuthRepositoryImpl(apiService: mockService);
});
```

### 5. Testing Model → Entity Conversion

```dart
test('should convert UserModel to User entity', () async {
  // Arrange
  const mockUserModel = UserModel(id: '1', email: 'test@example.com', name: 'Test');
  mockService.setSuccessResponse(mockUserModel);
  
  // Act
  final user = await repository.login(...);
  
  // Assert: Verify it's an entity, not a model
  expect(user, isA<User>());
  expect(user, isNot(isA<UserModel>()));
  expect(user.id, mockUserModel.id);
});
```

## 🎯 Why Test?

### Benefits

1. **Confidence**: Know your code works before deploying
2. **Documentation**: Tests show how code should be used
3. **Refactoring Safety**: Change code with confidence
4. **Bug Prevention**: Catch issues early
5. **Architecture Validation**: Tests verify Clean Architecture works

### What to Test

✅ **DO Test:**
- Business logic
- Data transformations (Model → Entity)
- Error handling
- Edge cases
- Integration between layers

❌ **DON'T Test:**
- Framework code (Flutter widgets, etc.)
- Third-party libraries
- Simple getters/setters
- Code that's just wiring things together

## 🚀 Running Tests

### Run All Tests
```bash
flutter test
```

### Run Specific Test File
```bash
flutter test test/data/services/auth_api_service_test.dart
```

### Run Tests with Coverage
```bash
flutter test --coverage
```

### Run Tests in Watch Mode (auto-rerun on changes)
```bash
flutter test --watch
```

## 📊 Test Coverage

Current coverage focuses on:
- ✅ **Services**: 100% coverage (all methods tested)
- ✅ **Repositories**: 100% coverage (all methods with success/failure scenarios)
- ✅ **Error Handling**: All error paths tested
- ✅ **Data Transformation**: Model → Entity conversion verified

## 🔄 Adding New Tests

### When Adding a New Service

1. Create test file: `test/data/services/new_service_test.dart`
2. Test all public methods
3. Test success and failure scenarios
4. Test edge cases

### When Adding a New Repository Method

1. Add tests to `auth_repository_impl_test.dart`
2. Create mocks for any new services
3. Test Model → Entity conversion
4. Test error propagation

### Example: Adding Signup Tests

```dart
group('signup', () {
  test('should return User entity when signup succeeds', () async {
    // Arrange
    const mockUserModel = UserModel(...);
    mockService.setSuccessResponse(mockUserModel);
    
    // Act
    final user = await repository.signup(...);
    
    // Assert
    expect(user, isA<User>());
  });
  
  test('should throw Exception when signup fails', () async {
    // Arrange
    mockService.setFailureResponse(Exception('Email already exists'));
    
    // Act & Assert
    expect(() => repository.signup(...), throwsException);
  });
});
```

## 🎓 Learning Resources

### Flutter Testing
- [Flutter Testing Docs](https://docs.flutter.dev/testing)
- [flutter_test package](https://api.flutter.dev/flutter/flutter_test/flutter_test-library.html)

### Testing Patterns
- [Arrange-Act-Assert](https://github.com/testdouble/contributing-tests/wiki/Arrange-Act-Assert)
- [Test-Driven Development](https://en.wikipedia.org/wiki/Test-driven_development)

### Mocking
- [Mockito Package](https://pub.dev/packages/mockito)
- [Manual Mocks vs Generated Mocks](https://dart.dev/guides/testing/create-mocks)

## 💡 Best Practices

1. **Test One Thing**: Each test should verify one behavior
2. **Descriptive Names**: Test names should explain what they test
3. **Independent Tests**: Tests shouldn't depend on each other
4. **Fast Tests**: Unit tests should run quickly (< 1 second each)
5. **Clear Assertions**: Use specific matchers (`isA<User>()` not just `isNotNull`)
6. **Test Edge Cases**: Don't just test the happy path
7. **Mock External Dependencies**: Don't make real API calls in unit tests

## 🐛 Common Issues

### Issue: Tests timing out
**Solution:** Add timeout or reduce delays in mocks
```dart
test('...', () async {
  // ...
}, timeout: const Timeout(Duration(seconds: 5)));
```

### Issue: Mock not working
**Solution:** Ensure mock is properly injected
```dart
repository = AuthRepositoryImpl(apiService: mockService); // ✅
// Not: repository = AuthRepositoryImpl(); // ❌
```

### Issue: Async test failing
**Solution:** Make sure test function is `async` and you `await`
```dart
test('...', () async {  // ✅ async
  final result = await service.login(...);  // ✅ await
});
```

## ✅ Summary

- **20 tests** covering all services and repositories
- **Manual mocks** for easy understanding
- **Comprehensive coverage** of success and failure scenarios
- **Clean Architecture** principles maintained in tests
- **Easy to extend** when adding new features

**Run `flutter test` to see all tests pass!** 🎉

