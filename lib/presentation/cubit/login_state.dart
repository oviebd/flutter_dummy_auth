import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';

/// PRESENTATION LAYER - LoginState
/// 
/// WHAT: Represents all possible states of the login screen
/// WHY: UI needs to know: is it loading? did it succeed? is there an error?
/// 
/// Key Concepts:
/// 1. Immutability: States are immutable (can't change after creation)
/// 2. Equatable: Makes state comparison easy (Cubit only rebuilds if state actually changed)
/// 3. Sealed classes: All possible states are defined here
/// 
/// Why Cubit instead of setState?
/// - setState: Only works in StatefulWidget, hard to test, logic mixed with UI
/// - Cubit: Separates logic from UI, testable, reusable, predictable state flow
/// 
/// State Flow Diagram:
/// Initial → (user taps login) → Loading → Success OR Error
/// 
/// Each state tells UI exactly what to show!

abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

/// Initial state: User hasn't done anything yet
class LoginInitial extends LoginState {
  const LoginInitial();
}

/// Loading state: Login request is in progress
/// 
/// Why separate state? UI needs to show loading indicator, disable button
/// `isGoogle` lets UI know which button should show the spinner.
class LoginLoading extends LoginState {
  final bool isGoogle;

  const LoginLoading({this.isGoogle = false});

  @override
  List<Object?> get props => [isGoogle];
}

/// Success state: Login succeeded, we have user data
/// 
/// Why store user? UI might want to display user info or navigate
class LoginSuccess extends LoginState {
  final User user;

  const LoginSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

/// Error state: Login failed, show error message
/// 
/// Why store message? UI needs to display specific error to user
class LoginError extends LoginState {
  final String message;

  const LoginError(this.message);

  @override
  List<Object?> get props => [message];
}

