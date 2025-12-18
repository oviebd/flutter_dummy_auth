import '../../domain/entities/user.dart';

/// DATA LAYER - UserModel
/// 
/// WHAT: Represents how User data comes from API/database
/// WHY: Models can have extra fields (like JSON parsing) that entities don't need
/// 
/// Key Difference: Model vs Entity
/// - Entity (domain/user.dart): What the app thinks a User is
/// - Model (this file): How User is stored/transmitted (JSON, database, etc.)
/// 
/// Example: API might return {"user_id": "123", "email": "..."}
/// But our Entity uses "id", not "user_id"
/// Model handles this conversion!

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
  });

  /// Convert JSON (from API) to UserModel
  /// 
  /// Why factory? Creates instance from external data
  /// Why fromJson? Standard pattern for API responses
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
    );
  }

  /// Convert UserModel to JSON (for sending to API)
  /// 
  /// Why toJson? When we need to send data back to server
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
    };
  }

  /// Convert Model to Entity (they're the same here, but pattern matters)
  /// 
  /// Why this method? Makes it explicit that we're converting data → domain
  /// In complex apps, models might have extra fields we don't want in entities
  User toEntity() {
    return User(
      id: id,
      email: email,
      name: name,
    );
  }
}


