/// DOMAIN LAYER - User Entity
/// 
/// WHAT: A pure Dart class representing a User in our business logic
/// WHY: Domain layer has NO Flutter dependencies - it's pure business logic
/// 
/// Key Concepts:
/// - Entity = Business object (what the app cares about)
/// - No Flutter imports = Can be used in any Dart project
/// - Immutable = Once created, can't be changed (safer, predictable)
/// 
/// This is what our app "thinks" a User is, regardless of how it's stored
/// (database, API, local file, etc.)

class User {
  final String id;
  final String email;
  final String name;

  const User({
    required this.id,
    required this.email,
    required this.name,
  });

  /// Why override toString? Makes debugging easier
  @override
  String toString() => 'User(id: $id, email: $email, name: $name)';
}


