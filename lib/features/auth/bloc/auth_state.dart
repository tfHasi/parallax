/// Type of states emitted by the authentication bloc.
abstract class AuthState {}

/// Indicates that authentication has not been attempted yet.
class AuthInitial extends AuthState {}

/// Indicates that an authentication request is in progress.
class AuthLoading extends AuthState {}

/// Indicates authentication succeeded and carries the returned token.
class AuthSuccess extends AuthState {
  AuthSuccess(this.token);

  final String token;
}

/// Indicates authentication failed and carries a user-friendly message.
class AuthFailure extends AuthState {
  AuthFailure(this.message);

  final String message;
}
