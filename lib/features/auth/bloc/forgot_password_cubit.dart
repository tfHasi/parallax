import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';

/// Coordinates a password-reset request and emits its result.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._repository) : super(const ForgotPasswordInitial());

  final AuthRepository _repository;

  Future<void> submit(String email) async {
    emit(const ForgotPasswordLoading());
    try {
      final message = await _repository.forgotPassword(email);
      emit(ForgotPasswordSuccess(message));
    } on AuthException catch (error) {
      emit(ForgotPasswordFailure(error.message));
    }
  }
}

/// Base state for password-reset requests.
abstract class ForgotPasswordState {
  const ForgotPasswordState();
}

/// Indicates that no password-reset request has been made.
class ForgotPasswordInitial extends ForgotPasswordState {
  const ForgotPasswordInitial();
}

/// Indicates that a password-reset request is in progress.
class ForgotPasswordLoading extends ForgotPasswordState {
  const ForgotPasswordLoading();
}

/// Contains the success message returned by the server.
class ForgotPasswordSuccess extends ForgotPasswordState {
  const ForgotPasswordSuccess(this.message);

  final String message;
}

/// Contains a user-friendly password-reset error.
class ForgotPasswordFailure extends ForgotPasswordState {
  const ForgotPasswordFailure(this.message);

  final String message;
}
