/// CORE - AppRoutes
/// 
/// WHAT: Centralized route names
/// WHY: Avoid magic strings, prevent typos, easy refactoring
/// 
/// Benefits:
/// 1. Type-safe: Compiler catches typos
/// 2. Centralized: Change route name in one place
/// 3. Autocomplete: IDE suggests route names
/// 4. Refactoring: Easy to rename routes
/// 
/// Usage:
/// Navigator.pushNamed(context, AppRoutes.login);
/// Instead of: Navigator.pushNamed(context, '/login'); // ❌ Magic string

class AppRoutes {
  // Private constructor: Can't instantiate this class
  // It's just a container for constants
  AppRoutes._();

  static const String login = '/login';
  static const String home = '/home';
  
  // Future routes we'll add:
  // static const String signup = '/signup';
  // static const String profile = '/profile';
}


