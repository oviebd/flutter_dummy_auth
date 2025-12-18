# Flutter Clean Architecture with Cubit - Complete Guide

## 📚 Table of Contents
1. [Why This Architecture?](#why-this-architecture)
2. [Architecture Layers Explained](#architecture-layers-explained)
3. [Data Flow Diagram](#data-flow-diagram)
4. [Key Concepts](#key-concepts)
5. [Common Beginner Mistakes](#common-beginner-mistakes)
6. [How to Extend This App](#how-to-extend-this-app)
7. [Cubit vs Bloc](#cubit-vs-bloc)

---

## Why This Architecture?

### Why Cubit instead of setState?

**setState Problems:**
- ❌ Logic mixed with UI (hard to test)
- ❌ Can't reuse logic in other screens
- ❌ Hard to track state changes
- ❌ No separation of concerns

**Cubit Benefits:**
- ✅ Logic separated from UI
- ✅ Testable (can test Cubit without UI)
- ✅ Reusable (same Cubit can be used in multiple screens)
- ✅ Predictable state flow
- ✅ Easy to debug (can see all state changes)

### Why Repository Pattern?

**Without Repository:**
```
UI → API Service directly
```
Problems:
- ❌ UI depends on API implementation
- ❌ Hard to test (need real API)
- ❌ Can't swap data sources (API → Local DB → Cache)

**With Repository:**
```
UI → Repository Interface → Repository Implementation → API Service
```
Benefits:
- ✅ UI doesn't know about API
- ✅ Easy to test (mock repository)
- ✅ Can swap implementations (API, local storage, cache)

---

## Architecture Layers Explained

### 1. Domain Layer (Pure Business Logic)
**Location:** `lib/domain/`

**What it contains:**
- Entities (User)
- Repository interfaces (AuthRepository)

**Key Rules:**
- ✅ NO Flutter imports
- ✅ NO dependencies on other layers
- ✅ Pure Dart code
- ✅ Business logic only

**Why?** Domain layer is the "core" of your app. It defines WHAT your app does, not HOW.

### 2. Data Layer (How We Get Data)
**Location:** `lib/data/`

**What it contains:**
- Models (UserModel - JSON serialization)
- API Services (AuthApiService - HTTP calls)
- Repository Implementations (AuthRepositoryImpl)

**Key Rules:**
- ✅ Implements domain interfaces
- ✅ Converts Models → Entities
- ✅ Handles external data sources

**Why?** Data layer knows HOW to get data (API, database, etc.) but doesn't know WHY.

### 3. Presentation Layer (UI & State Management)
**Location:** `lib/presentation/`

**What it contains:**
- Cubits (LoginCubit - business logic)
- States (LoginState - UI state)
- Pages (LoginPage - UI widgets)

**Key Rules:**
- ✅ UI is "dumb" (just displays state)
- ✅ Cubit contains logic
- ✅ States are immutable

**Why?** Presentation layer connects user actions to business logic.

### 4. Core Layer (Shared Utilities)
**Location:** `lib/core/`

**What it contains:**
- Routes (AppRoutes)
- Validators (Validators)
- Reusable widgets (PrimaryButton)

**Key Rules:**
- ✅ Shared across entire app
- ✅ No business logic
- ✅ Pure utilities

---

## Data Flow Diagram

```
┌─────────────┐
│   LoginPage │  (UI - Presentation Layer)
│  (User taps │
│   button)   │
└──────┬──────┘
       │
       │ 1. context.read<LoginCubit>().login(email, password)
       ▼
┌─────────────┐
│ LoginCubit  │  (State Management - Presentation Layer)
│             │
│ - Validates │
│ - Emits     │
│   Loading   │
└──────┬──────┘
       │
       │ 2. await _authRepository.login(email, password)
       ▼
┌──────────────────┐
│ AuthRepository   │  (Interface - Domain Layer)
│    (Interface)   │
└──────┬───────────┘
       │
       │ 3. Implementation
       ▼
┌──────────────────────┐
│ AuthRepositoryImpl   │  (Implementation - Data Layer)
│                      │
│ - Calls API Service  │
│ - Converts Model →   │
│   Entity             │
└──────┬───────────────┘
       │
       │ 4. await _apiService.login(email, password)
       ▼
┌──────────────────┐
│  AuthApiService  │  (API Calls - Data Layer)
│                  │
│ - HTTP Request   │
│ - Returns Model  │
└──────┬───────────┘
       │
       │ 5. Returns UserModel
       │
       │ (Flow reverses back up)
       │
       │ 6. Model → Entity conversion
       │ 7. Entity returned to Cubit
       │ 8. Cubit emits Success state
       │ 9. UI rebuilds with new state
       │ 10. BlocListener navigates to Home
```

---

## Key Concepts

### State Immutability

**Why states must be immutable:**
```dart
// ❌ WRONG - Mutating state
class LoginState {
  String email = '';
  void setEmail(String e) { email = e; } // BAD!
}

// ✅ CORRECT - Immutable state
class LoginState {
  final String email;
  const LoginState(this.email);
}
```

**Benefits:**
- Predictable: State can't change unexpectedly
- Testable: Easy to compare states
- Thread-safe: No race conditions

### Equatable

**Why Equatable?**
```dart
// Without Equatable
final state1 = LoginSuccess(user);
final state2 = LoginSuccess(user);
state1 == state2; // false (different objects)

// With Equatable
final state1 = LoginSuccess(user);
final state2 = LoginSuccess(user);
state1 == state2; // true (same values)
```

**Without Equatable:** Cubit can't tell if state actually changed, might rebuild unnecessarily.

### BlocBuilder vs BlocListener

**BlocBuilder:**
- Rebuilds UI when state changes
- Use for: Showing/hiding widgets, changing colors, displaying data

**BlocListener:**
- Reacts to state changes (side effects)
- Use for: Navigation, showing snackbars, analytics, logging
- Does NOT rebuild UI

**Example:**
```dart
BlocListener<LoginCubit, LoginState>(
  listener: (context, state) {
    if (state is LoginSuccess) {
      Navigator.pushNamed(context, '/home'); // Side effect
    }
  },
  child: BlocBuilder<LoginCubit, LoginState>(
    builder: (context, state) {
      return Text(state is LoginLoading ? 'Loading...' : 'Ready'); // UI
    },
  ),
)
```

---

## Common Beginner Mistakes

### 1. ❌ Calling Repository Directly from UI

```dart
// ❌ WRONG
ElevatedButton(
  onPressed: () async {
    final user = await repository.login(email, password);
    // ...
  },
)

// ✅ CORRECT
ElevatedButton(
  onPressed: () {
    context.read<LoginCubit>().login(email: email, password: password);
  },
)
```

**Why?** UI should be "dumb". All logic belongs in Cubit.

### 2. ❌ Using setState in Cubit

```dart
// ❌ WRONG
class LoginCubit extends Cubit<LoginState> {
  void login() {
    setState(() { isLoading = true; }); // NO! setState is for StatefulWidget
  }
}

// ✅ CORRECT
class LoginCubit extends Cubit<LoginState> {
  void login() {
    emit(LoginLoading()); // Use emit() to change state
  }
}
```

### 3. ❌ Mutating State

```dart
// ❌ WRONG
void updateEmail(String email) {
  state.email = email; // States are immutable!
  emit(state);
}

// ✅ CORRECT
void updateEmail(String email) {
  emit(LoginState(email: email)); // Create new state
}
```

### 4. ❌ Forgetting Equatable

```dart
// ❌ WRONG
class LoginState {
  final String message;
  LoginState(this.message);
}

// ✅ CORRECT
class LoginState extends Equatable {
  final String message;
  LoginState(this.message);
  
  @override
  List<Object?> get props => [message];
}
```

### 5. ❌ Not Handling Errors

```dart
// ❌ WRONG
Future<void> login() async {
  final user = await repository.login(); // What if it throws?
  emit(LoginSuccess(user));
}

// ✅ CORRECT
Future<void> login() async {
  try {
    final user = await repository.login();
    emit(LoginSuccess(user));
  } catch (e) {
    emit(LoginError(e.toString()));
  }
}
```

### 6. ❌ Validation in UI

```dart
// ❌ WRONG
TextFormField(
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Required';
    }
    if (!value.contains('@')) {
      return 'Invalid email';
    }
    // ... more validation logic in UI
  },
)

// ✅ CORRECT
TextFormField(
  validator: (value) => Validators.validateEmail(value), // Centralized
)
```

---

## How to Extend This App

### Adding Signup Feature

1. **Domain Layer:**
```dart
// domain/repositories/auth_repository.dart
Future<User> signup({
  required String email,
  required String password,
  required String name,
});
```

2. **Data Layer:**
```dart
// data/services/auth_api_service.dart
Future<UserModel> signup({...}) async { ... }

// data/repositories/auth_repository_impl.dart
@override
Future<User> signup({...}) async {
  final userModel = await _apiService.signup(...);
  return userModel.toEntity();
}
```

3. **Presentation Layer:**
```dart
// presentation/cubit/signup_state.dart
class SignupState extends Equatable { ... }

// presentation/cubit/signup_cubit.dart
class SignupCubit extends Cubit<SignupState> {
  Future<void> signup({...}) async { ... }
}

// presentation/pages/signup_page.dart
class SignupPage extends StatelessWidget { ... }
```

### Adding Token Storage

1. **Add dependency:** `shared_preferences` or `flutter_secure_storage`

2. **Update Repository:**
```dart
// domain/repositories/auth_repository.dart
Future<void> saveToken(String token);
Future<String?> getToken();
```

3. **Update RepositoryImpl:**
```dart
// data/repositories/auth_repository_impl.dart
@override
Future<void> saveToken(String token) async {
  await _storageService.saveToken(token);
}
```

### Adding Logout Feature

1. **Domain:**
```dart
Future<void> logout();
```

2. **Data:**
```dart
Future<void> logout() async {
  await _storageService.clearToken();
  await _apiService.logout();
}
```

3. **Presentation:**
```dart
// In LoginCubit or new AuthCubit
Future<void> logout() async {
  await _authRepository.logout();
  emit(LoggedOut());
}
```

---

## Cubit vs Bloc

### Cubit (What we're using)
```dart
class LoginCubit extends Cubit<LoginState> {
  Future<void> login() async {
    emit(LoginLoading());
    try {
      final user = await repository.login();
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginError(e.toString()));
    }
  }
}
```

**Pros:**
- ✅ Simpler (less boilerplate)
- ✅ Easier to learn
- ✅ Direct method calls
- ✅ Perfect for simple state changes

**Cons:**
- ❌ Can't track events (only states)
- ❌ Less powerful for complex flows

### Bloc (Alternative)
```dart
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
  }
  
  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    // ...
  }
}
```

**Pros:**
- ✅ Tracks events (can see what triggered state change)
- ✅ More powerful for complex flows
- ✅ Better for analytics (can log all events)

**Cons:**
- ❌ More boilerplate
- ❌ Steeper learning curve

### When to Use Which?

- **Cubit:** Simple apps, CRUD operations, straightforward state changes
- **Bloc:** Complex apps, need event tracking, analytics, complex state machines

**You can refactor Cubit → Bloc later if needed!**

---

## Testing Strategy

### Unit Test Cubit
```dart
test('login emits success when repository succeeds', () async {
  final mockRepository = MockAuthRepository();
  final cubit = LoginCubit(authRepository: mockRepository);
  
  when(mockRepository.login(...)).thenAnswer((_) async => user);
  
  cubit.login(email: 'test@example.com', password: 'password');
  
  expect(cubit.state, isA<LoginSuccess>());
});
```

### Widget Test UI
```dart
testWidgets('shows loading indicator when loading', (tester) async {
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => LoginCubit(...),
      child: LoginPage(),
    ),
  );
  
  await tester.tap(find.byType(ElevatedButton));
  await tester.pump();
  
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
});
```

---

## Summary

### Architecture Benefits:
1. **Testable:** Each layer can be tested independently
2. **Maintainable:** Changes in one layer don't affect others
3. **Scalable:** Easy to add new features
4. **Reusable:** Components can be reused across app

### Key Takeaways:
1. ✅ UI is "dumb" - just displays state
2. ✅ Cubit contains logic - handles business rules
3. ✅ Repository abstracts data source - easy to swap
4. ✅ Domain is pure - no dependencies
5. ✅ States are immutable - predictable

### Next Steps:
1. Add signup feature
2. Add token storage
3. Add logout
4. Add form state management (email/password in state)
5. Add remember me checkbox
6. Add forgot password flow

---

**Remember:** Architecture is about making code maintainable and testable. Start simple, refactor when needed!


