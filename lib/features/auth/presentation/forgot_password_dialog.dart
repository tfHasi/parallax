import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/underline_text_field.dart';
import '../bloc/forgot_password_cubit.dart';

/// Presents the password-reset form and its request status.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

/// Owns the email controller and inline validation messages.
class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _emailController = TextEditingController();
  String? _validationError;
  String? _requestError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _validationError = 'Enter your email.';
        _requestError = null;
      });
      return;
    }
    if (!email.contains('@')) {
      setState(() {
        _validationError = 'Enter a valid email address.';
        _requestError = null;
      });
      return;
    }

    setState(() {
      _validationError = null;
      _requestError = null;
    });
    context.read<ForgotPasswordCubit>().submit(email);
  }

  void _clearInlineError() {
    if (_validationError == null && _requestError == null) return;
    setState(() {
      _validationError = null;
      _requestError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (context, state) {
        if (state is ForgotPasswordSuccess) {
          final messenger = ScaffoldMessenger.of(context);
          Navigator.of(context).pop();
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is ForgotPasswordFailure) {
          setState(() => _requestError = state.message);
        }
      },
      builder: (context, state) {
        final error = _validationError ?? _requestError;
        final isLoading = state is ForgotPasswordLoading;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          backgroundColor: AppColors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Forgot password?',
                  style: AppTextStyles.forgotPasswordTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  "Enter your email and we'll send you instructions to reset your password",
                  style: AppTextStyles.forgotPasswordBody,
                ),
                const SizedBox(height: 12),
                UnderlineTextField(
                  controller: _emailController,
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  lineColor: AppColors.fieldUnderline,
                  onChanged: (_) => _clearInlineError(),
                ),
                if (error != null) ...[
                  const SizedBox(height: 4),
                  Text(error, style: AppTextStyles.forgotPasswordError),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                    label: 'Submit',
                    onPressed: isLoading ? null : _submit,
                    isLoading: isLoading,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
