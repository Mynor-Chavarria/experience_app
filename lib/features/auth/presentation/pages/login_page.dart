import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../e-commerce/presentation/pages/admin_products_page.dart';
import '../../../e-commerce/presentation/pages/products_page.dart';
import '../../../onboarding/presentation/widgets/next_action_button.dart';
import '../../data/repositories/auth_repository_impl.dart';
import 'sign_up_page.dart';
import '../providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  static const routeName = '/login';

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordHidden = true;
  bool _hasEmailError = false;
  bool _hasPasswordError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (!next.hasError) return;

      final error = next.error;
      final message = error is AuthException
          ? error.message
          : 'Authentication failed. Try again.';

      setState(() {
        _hasEmailError = true;
        _hasPasswordError = true;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });

    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _LoginHero(),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 48, 24, 12),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Welcome!',
                                  style: TextStyle(
                                    color: Color(0xFF111111),
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 34),
                                _LoginTextField(
                                  controller: _emailController,
                                  hintText: 'Email Address',
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: _validateEmail,
                                  hasError: _hasEmailError,
                                  onChanged: (_) {
                                    if (!_hasEmailError) return;
                                    setState(() {
                                      _hasEmailError = false;
                                    });
                                  },
                                ),
                                const SizedBox(height: 22),
                                _LoginTextField(
                                  controller: _passwordController,
                                  hintText: 'Password',
                                  obscureText: _isPasswordHidden,
                                  textInputAction: TextInputAction.done,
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
                                  onChanged: (_) {
                                    if (!_hasPasswordError) return;
                                    setState(() {
                                      _hasPasswordError = false;
                                    });
                                  },
                                  onSubmitted: (_) => _submit(),
                                ),
                                const SizedBox(height: 18),
                                TextButton(
                                  onPressed: authState.isLoading
                                      ? null
                                      : _sendPasswordReset,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Forgot password?',
                                    style: TextStyle(
                                      color: Color(0xFF006FFD),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                NextActionButton(
                                  label: 'Login',
                                  isLoading: authState.isLoading,
                                  onPressed: _submit,
                                  backgroundColor: const Color(0xFF0878FF),
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: TextButton(
                                    onPressed: authState.isLoading
                                        ? null
                                        : () => context.push(
                                            SignUpPage.routeName,
                                          ),
                                    child: const Text.rich(
                                      TextSpan(
                                        text: 'Not a member? ',
                                        style: TextStyle(
                                          color: Color(0xFF9A9CA8),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: 'Register now',
                                            style: TextStyle(
                                              color: Color(0xFF006FFD),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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

    final emailError = _validateEmail(_emailController.text) != null;
    final passwordError = _validatePassword(_passwordController.text) != null;

    setState(() {
      _hasEmailError = emailError;
      _hasPasswordError = passwordError;
    });

    if (!_formKey.currentState!.validate()) return;

    final user = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (user != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      context.go(
        user.isAdmin ? AdminProductsPage.routeName : ProductsPage.routeName,
      );
    }
  }

  Future<void> _sendPasswordReset() async {
    final emailError = _validateEmail(_emailController.text);
    if (emailError != null) {
      setState(() {
        _hasEmailError = true;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Enter your email first.')),
        );
      return;
    }

    final sent = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(_emailController.text);

    if (sent && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Password reset email sent.')),
        );
    }
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (email.isEmpty) return 'Email is required.';
    if (!emailRegex.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Password is required.';
    if ((value ?? '').length < 6) return 'Use at least 6 characters.';
    return null;
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = screenHeight < 720 ? 300.0 : 390.0;

    return SizedBox(
      height: heroHeight,
      child: ColoredBox(
        color: const Color(0xFFEAF2FF),
        child: Center(
          child: Icon(
            Icons.image_outlined,
            size: 42,
            color: const Color(0xFFB7DCFF).withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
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
