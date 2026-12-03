import 'package:flutter/material.dart';
import 'package:hex_flutter_template/core/config/app_strings.dart';
import 'package:hex_flutter_template/core/widgets/app_button.dart';
import 'package:hex_flutter_template/core/widgets/app_text_field.dart';

/// Reusable authentication form supporting login and registration modes.
class AuthForm extends StatefulWidget {
  final bool isRegister;
  final bool isLoading;
  final Future<void> Function({
    required String email,
    required String password,
    String? name,
  }) onSubmit;

  const AuthForm({
    super.key,
    this.isRegister = false,
    this.isLoading = false,
    required this.onSubmit,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSubmit(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: widget.isRegister ? _nameController.text.trim() : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.isRegister) ...[
            AppTextField(
              controller: _nameController,
              label: AppStrings.nameLabel,
              placeholder: 'Jane Doe',
              prefixIcon: Icons.person_outline,
              isRequired: true,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Name is required';
                }
                if (val.trim().length < 2) {
                  return 'Name must be at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
          ],
          AppTextField(
            controller: _emailController,
            label: AppStrings.emailLabel,
            placeholder: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            isRequired: true,
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Email is required';
              }
              if (!val.contains('@') || !val.contains('.')) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _passwordController,
            label: AppStrings.passwordLabel,
            placeholder: '••••••••',
            isPassword: true,
            prefixIcon: Icons.lock_outline,
            isRequired: true,
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Password is required';
              }
              if (val.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          AppButton(
            label: widget.isRegister ? AppStrings.registerButton : AppStrings.loginButton,
            isLoading: widget.isLoading,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
