import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_scaffold.dart';

const _googleServerClientId =
    '104840490816-nmpgj6tk43iumdcbbqqav5m9de6rt65o.apps.googleusercontent.com';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isRegistering = false;
  bool _isSubmitting = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isSigningInWithGoogle = false;
  Future<void>? _googleSignInInitialization;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _switchMode(bool isRegistering) {
    _formKey.currentState?.reset();
    _passwordController.clear();
    _confirmPasswordController.clear();
    setState(() {
      _isRegistering = isRegistering;
      _showPassword = false;
      _showConfirmPassword = false;
    });
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  void _showAuthUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Authentication is not connected yet.')),
    );
  }

  Future<void> _continueWithGoogle() async {
    if (_isSigningInWithGoogle) return;
    setState(() => _isSigningInWithGoogle = true);

    try {
      _googleSignInInitialization ??= GoogleSignIn.instance.initialize(
        serverClientId: _googleServerClientId,
      );
      await _googleSignInInitialization;
      await GoogleSignIn.instance.authenticate();
      if (mounted) _continueAsGuest();
    } on GoogleSignInException catch (error) {
      if (mounted) {
        final message = switch (error.code) {
          GoogleSignInExceptionCode.canceled => 'Google sign-in was canceled. If you selected an account, check the Android OAuth package and SHA-1 settings.',
          GoogleSignInExceptionCode.clientConfigurationError => 'Google sign-in configuration is invalid. Check the Android OAuth setup.',
          _ => error.description ?? 'Google sign-in failed.',
        };
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _isSigningInWithGoogle = false);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (_isRegistering) {
      _showAuthUnavailable();
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      await context.read<AuthState>().login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;

      final navigator = Navigator.of(context);
      if (navigator.canPop()) {
        navigator.pop(true);
      } else {
        _continueAsGuest();
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.statusCode == 400 || error.statusCode == 401
                  ? 'Unable to log in with the provided credentials.'
                  : error.statusCode == 403
                  ? 'This account has been banned'
                  : 'Server error (${error.statusCode}). Please try again later.',
            ),
          ),
        );
      }
    } on NetworkException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _continueAsGuest() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(false);
    } else {
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const AppScaffold()),
      );
    }
  }

  Widget _buildField({
    required String label,
    required String hint,
    required String keyName,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    TextEditingController? controller,
    Widget? suffixIcon,
    bool obscureText = false,
    Iterable<String>? autofillHints,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            key: ValueKey(keyName),
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            autofillHints: autofillHints,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: const Color(0xFFF5F7F8),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              suffixIcon: suffixIcon,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppColors.primary1.withValues(alpha: 0.3),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppColors.primary1.withValues(alpha: 0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.primary1,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required String hint,
    required String keyName,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    return _buildField(
      label: label,
      hint: hint,
      keyName: keyName,
      controller: controller,
      obscureText: !visible,
      validator: validator,
      autofillHints: const [AutofillHints.password],
      suffixIcon: TextButton(
        onPressed: onToggleVisibility,
        child: Text(visible ? 'Hide' : 'Show'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg.png'),
                fit: BoxFit.none,
                repeat: ImageRepeat.repeat,
                alignment: Alignment.topLeft,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: 20),
                          child: Text(
                            'FillMyDish',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.primary1,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        _buildFormCard(),
                        const SizedBox(height: 20),
                        const Text(
                          'PBP E Group 12\nFaculty of Computer Science\nUniversity of Indonesia',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_isSubmitting)
            const Positioned.fill(
              child: Stack(
                children: [
                  ModalBarrier(color: Color(0x73000000), dismissible: false),
                  Center(
                    child: CircularProgressIndicator(color: AppColors.primary1),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFFFFCA40).withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isRegistering ? 'Register' : 'Login',
              style: const TextStyle(
                color: AppColors.primary1,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildField(
              label: 'Username',
              hint: 'Enter Your Username',
              keyName: 'auth_username',
              controller: _usernameController,
              autofillHints: const [AutofillHints.username],
              validator: (value) => _requiredValidator(value, 'Username'),
            ),
            if (_isRegistering) ...[
              _buildField(
                label: 'Email',
                hint: 'Enter Your Email',
                keyName: 'auth_email',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: (value) {
                  final requiredError = _requiredValidator(value, 'Email');
                  if (requiredError != null) return requiredError;
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value!.trim())) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
              ),
              _buildField(
                label: 'Full Name',
                hint: 'Enter Your Full Name',
                keyName: 'auth_full_name',
                autofillHints: const [AutofillHints.name],
                validator: (value) => _requiredValidator(value, 'Full name'),
              ),
            ],
            _buildPasswordField(
              label: 'Password',
              hint: 'Enter Your Password',
              keyName: 'auth_password',
              controller: _passwordController,
              visible: _showPassword,
              onToggleVisibility: () {
                setState(() => _showPassword = !_showPassword);
              },
              validator: (value) => _requiredValidator(value, 'Password'),
            ),
            if (_isRegistering)
              _buildPasswordField(
                label: 'Confirm Password',
                hint: 'Confirm Your Password',
                keyName: 'auth_confirm_password',
                controller: _confirmPasswordController,
                visible: _showConfirmPassword,
                onToggleVisibility: () {
                  setState(() {
                    _showConfirmPassword = !_showConfirmPassword;
                  });
                },
                validator: (value) {
                  final requiredError = _requiredValidator(
                    value,
                    'Confirm password',
                  );
                  if (requiredError != null) return requiredError;
                  if (value != _passwordController.text) {
                    return 'Passwords do not match.';
                  }
                  return null;
                },
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _switchMode(!_isRegistering),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary1,
                      side: const BorderSide(
                        color: AppColors.primary1,
                        width: 2,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(_isRegistering ? 'Cancel' : 'Register'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary1,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(_isRegistering ? 'Create Account' : 'Login'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isSigningInWithGoogle ? null : _continueWithGoogle,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: AppColors.primary1.withValues(alpha: 0.25),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: _isSigningInWithGoogle
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFF4285F4),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              label: Text(
                _isSigningInWithGoogle
                    ? 'Connecting...'
                    : _isRegistering
                    ? 'Sign up with Google'
                    : 'Continue with Google',
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _continueAsGuest,
              child: const Text('Continue without signing in'),
            ),
          ],
        ),
      ),
    );
  }
}
