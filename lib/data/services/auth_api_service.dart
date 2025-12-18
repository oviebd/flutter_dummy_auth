import '../models/user_model.dart';

/// DATA LAYER - AuthApiService
/// 
/// WHAT: Simulates API calls for authentication
/// WHY: In real app, this would make HTTP requests. Here we fake it for learning.
/// 
/// This is the "lowest level" - it talks to external world (API, database, etc.)
/// 
/// Architecture Flow:
/// UI → Cubit → Repository → ApiService (this) → Network
/// 
/// Why separate service? 
/// - Repository can switch between API, local storage, cache, etc.
/// - Easy to test (mock this service)
/// - Single responsibility: "I talk to the API"

class AuthApiService {
  /// Simulate network delay (real APIs take time)
  static const Duration _networkDelay = Duration(seconds: 2);

  /// Fake login - simulates API call
  /// 
  /// Valid credentials: email="test@example.com", password="password123"
  /// Any other combination will fail
  /// 
  /// Why async? Network calls are asynchronous
  /// Why Future? Represents a value that will be available later
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Simulate API validation
    if (email == 'test@example.com' && password == 'password123') {
      // Success: Return user data (as if from API)
      return UserModel(
        id: '1',
        email: email,
        name: 'Test User',
      );
    } else {
      // Failure: Throw exception (as real API would)
      throw Exception('Invalid email or password');
    }
  }

  /// In a real app, this would look like:
  /// 
  /// Future<UserModel> login({required String email, required String password}) async {
  ///   final response = await http.post(
  ///     Uri.parse('https://api.example.com/login'),
  ///     body: {'email': email, 'password': password},
  ///   );
  ///   
  ///   if (response.statusCode == 200) {
  ///     return UserModel.fromJson(jsonDecode(response.body));
  ///   } else {
  ///     throw Exception('Login failed');
  ///   }
  /// }
}


