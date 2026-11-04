import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/services.dart';
import '../../core/widgets/async_view.dart';
import 'reset_password_screen.dart';

/// Step 1 of the forgot-password flow: the trainee enters their Student ID or
/// email and a one-time reset code is emailed to their registered address
/// right away. They then enter it on [ResetPasswordScreen]. The request is
/// also logged for system_maintenance_admin, but needs no approval.
class ForgotPasswordRequestScreen extends StatefulWidget {
  const ForgotPasswordRequestScreen({super.key, required this.loginScreenBuilder});

  final WidgetBuilder loginScreenBuilder;

  @override
  State<ForgotPasswordRequestScreen> createState() => _ForgotPasswordRequestScreenState();
}

class _ForgotPasswordRequestScreenState extends State<ForgotPasswordRequestScreen> {
  final TextEditingController _identifierController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final identifier = _identifierController.text.trim();

    if (identifier.isEmpty) {
      AppSnack.error(context, 'Please enter your Student/Cadet ID or email.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final response = await AuthService.instance.forgotPassword(
        identifier: identifier,
      );
      if (!mounted) return;
      AppSnack.success(
        context,
        (response['message'] as String?) ?? 'A reset code was sent to your registered email.',
      );
      _goToEnterCode();
    } catch (error) {
      if (!mounted) return;
      AppSnack.error(context, describeError(error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _goToEnterCode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(
          loginScreenBuilder: widget.loginScreenBuilder,
          initialIdentifier: _identifierController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Forgot Password',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
          child: _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.lock_reset, color: AppColors.primaryMaroon, size: 56),
        const SizedBox(height: 16),
        const Text(
          'Reset your password',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        const Text(
          'Enter your Student ID or email and we will send a 6-digit reset code to the email address registered on your account.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 26),
        const _FieldLabel('Student ID / Email'),
        const SizedBox(height: 6),
        TextField(
          controller: _identifierController,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _isSubmitting ? null : _submit(),
          decoration: const InputDecoration(
            hintText: 'Enter your Student ID / Email',
            prefixIcon: Icon(Icons.person_outline, color: AppColors.primaryMaroon, size: 20),
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                    ),
                  )
                : const Text(
                    'SEND RESET CODE',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: GestureDetector(
            onTap: _goToEnterCode,
            child: const Text(
              'Already have a reset code?',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primaryMaroon),
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      ),
    );
  }
}
