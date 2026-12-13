/// Type of events handled by the authentication bloc.
abstract class AuthEvent {}

/// Requests authentication with the submitted email and password.
class LoginSubmitted extends AuthEvent {
  LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}
