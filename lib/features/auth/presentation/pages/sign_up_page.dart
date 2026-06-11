import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../e-commerce/presentation/pages/products_page.dart';
import '../../../onboarding/presentation/widgets/next_action_button.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../providers/auth_provider.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  static const routeName = '/signup';

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;
  bool _acceptedTerms = false;
  bool _hasNameError = false;
  bool _hasEmailError = false;
  bool _hasPasswordError = false;
  bool _hasConfirmPasswordError = false;
  bool _hasTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (!next.hasError) return;

      final error = next.error;
      final message = error is AuthException
          ? error.message
          : 'Sign up failed. Try again.';

      setState(() {
        _hasEmailError = true;
        _hasPasswordError = true;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });

    final authState = ref.watch(authControllerProvider);
    final canSubmit = _canSubmit;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 60,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sign up',
                        style: TextStyle(
                          color: Color(0xFF1F2028),
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Create an account to get started',
                        style: TextStyle(
                          color: Color(0xFF7E828E),
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 34),
                      _FieldLabel(label: 'Name', hasError: _hasNameError),
                      const SizedBox(height: 10),
                      _SignUpTextField(
                        controller: _nameController,
                        hintText: 'Your name',
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                        hasError: _hasNameError,
                        onChanged: (_) =>
                            _clearFieldError(() => _hasNameError = false),
                      ),
                      const SizedBox(height: 22),
                      _FieldLabel(
                        label: 'Email Address',
                        hasError: _hasEmailError,
                      ),
                      const SizedBox(height: 10),
                      _SignUpTextField(
                        controller: _emailController,
                        hintText: 'name@email.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                        hasError: _hasEmailError,
                        onChanged: (_) =>
                            _clearFieldError(() => _hasEmailError = false),
                      ),
                      const SizedBox(height: 22),
                      _FieldLabel(
                        label: 'Password',
                        hasError: _hasPasswordError,
                      ),
                      const SizedBox(height: 10),
                      _SignUpTextField(
                        controller: _passwordController,
                        hintText: 'Create a password',
                        obscureText: _isPasswordHidden,
                        textInputAction: TextInputAction.next,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _isPasswordHidden = !_isPasswordHidden;
                            });
                          },
                          icon: Icon(
                            _isPasswordHidden
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: const Color(0xFF8F929E),
                          ),
                        ),
                        validator: _validatePassword,
                        hasError: _hasPasswordError,
                        onChanged: (_) =>
                            _clearFieldError(() => _hasPasswordError = false),
                      ),
                      const SizedBox(height: 20),
                      _SignUpTextField(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm password',
                        obscureText: _isConfirmPasswordHidden,
                        textInputAction: TextInputAction.done,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordHidden =
                                  !_isConfirmPasswordHidden;
                            });
                          },
                          icon: Icon(
                            _isConfirmPasswordHidden
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: const Color(0xFF8F929E),
                          ),
                        ),
                        validator: _validateConfirmPassword,
                        hasError: _hasConfirmPasswordError,
                        onChanged: (_) => _clearFieldError(
                          () => _hasConfirmPasswordError = false,
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 28),
                      _TermsAgreement(
                        value: _acceptedTerms,
                        hasError: _hasTermsError,
                        onChanged: (value) {
                          setState(() {
                            _acceptedTerms = value ?? false;
                            _hasTermsError = false;
                          });
                        },
                      ),
                      const SizedBox(height: 28),
                      NextActionButton(
                        label: 'Sign up',
                        isLoading: authState.isLoading,
                        onPressed: canSubmit ? _submit : null,
                        backgroundColor: const Color(0xFF0878FF),
                        disabledBackgroundColor: const Color(0xFFB0B8D8),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _submit() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final nameError = _validateName(_nameController.text) != null;
    final emailError = _validateEmail(_emailController.text) != null;
    final passwordError = _validatePassword(_passwordController.text) != null;
    final confirmPasswordError =
        _validateConfirmPassword(_confirmPasswordController.text) != null;
    final termsError = !_acceptedTerms;

    setState(() {
      _hasNameError = nameError;
      _hasEmailError = emailError;
      _hasPasswordError = passwordError;
      _hasConfirmPasswordError = confirmPasswordError;
      _hasTermsError = termsError;
    });

    if (!_formKey.currentState!.validate() || termsError) {
      if (termsError) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Accept the terms and privacy policy to continue.'),
          ),
        );
      }
      return;
    }

    final user = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (user != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      context.go(ProductsPage.routeName);
    }
  }

  void _clearFieldError(VoidCallback clear) {
    setState(clear);
  }

  bool get _canSubmit {
    return _validateName(_nameController.text) == null &&
        _validateEmail(_emailController.text) == null &&
        _validatePassword(_passwordController.text) == null &&
        _validateConfirmPassword(_confirmPasswordController.text) == null &&
        _acceptedTerms;
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Name is required.';
    if (name.length < 2) return 'Enter your full name.';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (email.isEmpty) return 'Email is required.';
    if (!emailRegex.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecialCharacter = RegExp(r'[^A-Za-z0-9]').hasMatch(password);

    if (password.isEmpty) return 'Password is required.';
    if (password.length < 8) return 'Use at least 8 characters.';
    if (!hasUppercase) return 'Include at least one uppercase letter.';
    if (!hasLowercase) return 'Include at least one lowercase letter.';
    if (!hasNumber) return 'Include at least one number.';
    if (!hasSpecialCharacter) return 'Include at least one special character.';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? '').isEmpty) return 'Confirm your password.';
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.hasError});

  final String label;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: hasError ? const Color(0xFFE53935) : const Color(0xFF353743),
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _SignUpTextField extends StatelessWidget {
  const _SignUpTextField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.hasError = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? const Color(0xFFE53935)
        : const Color(0xFFD1D3DA);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      style: const TextStyle(
        color: Color(0xFF1A1D2E),
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        filled: hasError,
        fillColor: const Color(0xFFFFF1F1),
        hintStyle: const TextStyle(
          color: Color(0xFF9A9CA8),
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: hasError ? const Color(0xFFE53935) : const Color(0xFF006FFD),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
      ),
    );
  }
}

class _TermsAgreement extends StatelessWidget {
  const _TermsAgreement({
    required this.value,
    required this.hasError,
    required this.onChanged,
  });

  final bool value;
  final bool hasError;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 34,
          height: 34,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            side: BorderSide(
              color: hasError
                  ? const Color(0xFFE53935)
                  : const Color(0xFFD1D3DA),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            activeColor: const Color(0xFF0878FF),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: hasError
                      ? const Color(0xFFE53935)
                      : const Color(0xFF8A8E99),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
                children: [
                  const TextSpan(text: "I've read and agree with the "),
                  TextSpan(
                    text: 'Terms and\nConditions',
                    style: const TextStyle(
                      color: Color(0xFF006FFD),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const TextSpan(text: ' and the '),
                  TextSpan(
                    text: 'Privacy Policy.',
                    style: const TextStyle(
                      color: Color(0xFF006FFD),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
