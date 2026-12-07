import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:fillmydish_mobile/theme/app_colors.dart';

/// Colors taken from the web login card (style.css / styleguide.css).
class _LoginColors {
  static const Color card = Color(0xEBFFCA40); // rgba(255, 202, 64, 0.92)
  static const Color heading = Color(0xFF720000); // palette primary-600
  static const Color accent = Color(0xFF830000); // palette primary-500
  static const Color inputBg = Color(0xFFF5F7F8); // palette base-50
  static const Color inputBorder = Color(0x4D720000); // primary-600 @ 30%
  static const Color inputText = Color(0xFF222326);
  static const Color onAccent = Color(0xFFF8F9FA); // palette font-50
}

/// Login screen. Pops with `true` once the user is authenticated, which is
/// what `ensureLoggedIn` in auth_guard.dart expects.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onRegister});

  /// Called when the "Register" button is tapped. The app has no register
  /// screen yet, so when this is null a short message is shown instead.
  final VoidCallback? onRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _loading = false;
  String? _formError; // like Django's form.non_field_errors

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _formError = null;
    });

    final auth = context.read<AuthState>();
    final navigator = Navigator.of(context);

    try {
      await auth.login(_usernameController.text.trim(), _passwordController.text);
      if (!mounted) return;
      if (navigator.canPop()) navigator.pop(true);
    } on ApiException catch (e) {
      _showError(_messageFromApi(e));
    } on NetworkException catch (e) {
      _showError(e.message);
    } catch (_) {
      // Unexpected failures, e.g. a response body that isn't valid JSON.
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _formError = message);
  }

  /// DRF's token endpoint answers wrong credentials with
  /// {"non_field_errors": ["Unable to log in with provided credentials."]}.
  String _messageFromApi(ApiException e) {
    try {
      final body = jsonDecode(e.message);
      if (body is Map) {
        final errors = body['non_field_errors'];
        if (errors is List && errors.isNotEmpty) {
          return errors.join('\n');
        }
        final detail = body['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
      }
    } catch (_) {
      // Body wasn't JSON (e.g. an HTML error page); fall through.
    }
    if (e.statusCode == 400 || e.statusCode == 401) {
      return 'Unable to log in with the provided credentials.';
    }
    return 'Server error (${e.statusCode}). Please try again later.';
  }

  void _onRegister() {
    if (widget.onRegister != null) {
      widget.onRegister!();
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Registration is not available in the app yet.')),
      );
  }

  InputDecoration _inputDecoration() {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: _LoginColors.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: border(_LoginColors.inputBorder, 1),
      enabledBorder: border(_LoginColors.inputBorder, 1),
      focusedBorder: border(_LoginColors.accent, 2),
      errorBorder: border(_LoginColors.accent, 1),
      focusedErrorBorder: border(_LoginColors.accent, 2),
      errorStyle: const TextStyle(color: _LoginColors.heading, fontSize: 14),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _LoginColors.heading,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Same header as AppScaffold: small app name above the page title.
      appBar: AppBar(
        backgroundColor: AppColors.primary2,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FillMyDish',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
            Text(
              'Login',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          // Same tiled ingredient pattern as the rest of the app.
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/bg.png'),
              fit: BoxFit.none,
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: _buildCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: _LoginColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000), // rgba(0, 0, 0, 0.15)
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Login',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: _LoginColors.heading,
                ),
              ),
              const SizedBox(height: 24),

              if (_formError != null) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _formError!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _LoginColors.heading,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Username
              _label('Username'),
              TextFormField(
                controller: _usernameController,
                enabled: !_loading,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                autocorrect: false,
                enableSuggestions: false,
                style: const TextStyle(fontSize: 16, color: _LoginColors.inputText),
                decoration: _inputDecoration(),
                onChanged: (_) {
                  if (_formError != null) setState(() => _formError = null);
                },
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Username is required.'
                    : null,
              ),
              const SizedBox(height: 16),

              // Password + Show/Hide pill
              _label('Password'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      enabled: !_loading,
                      obscureText: _obscurePassword,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      autocorrect: false,
                      enableSuggestions: false,
                      style: const TextStyle(
                        fontSize: 16,
                        color: _LoginColors.inputText,
                      ),
                      decoration: _inputDecoration(),
                      onChanged: (_) {
                        if (_formError != null) setState(() => _formError = null);
                      },
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Password is required.'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    style: TextButton.styleFrom(
                      backgroundColor: _LoginColors.heading,
                      foregroundColor: _LoginColors.onAccent,
                      minimumSize: const Size(84, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 14.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(
                      _obscurePassword ? 'Show' : 'Hide',
                      semanticsLabel:
                          _obscurePassword ? 'Show password' : 'Hide password',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Register (outlined) + Login (filled), right-aligned like the web.
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    OutlinedButton(
                      onPressed: _loading ? null : _onRegister,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _LoginColors.heading,
                        side: const BorderSide(
                          color: _LoginColors.heading,
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 10,
                        ),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Register'),
                    ),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _LoginColors.accent,
                        foregroundColor: _LoginColors.onAccent,
                        disabledBackgroundColor: _LoginColors.accent,
                        disabledForegroundColor: _LoginColors.onAccent,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 10,
                        ),
                        minimumSize: const Size(110, 44),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _LoginColors.onAccent,
                              ),
                            )
                          : const Text('Login'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
