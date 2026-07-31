import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/preferences_service.dart';
import '../bloc/login_cubit.dart';
import '../bloc/login_state.dart';
import '../theme/auth_theme.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberEmail = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = PreferencesService.instance;
    final remember = await prefs.getRememberEmail();
    final email = await prefs.getSavedEmail();
    if (!mounted) return;
    setState(() {
      _rememberEmail = remember;
      if (remember && email != null && email.isNotEmpty) {
        _emailController.text = email;
      }
    });
  }

  Future<void> _persistEmailPreference() async {
    final prefs = PreferencesService.instance;
    await prefs.setRememberEmail(_rememberEmail);
    if (_rememberEmail) {
      await prefs.setSavedEmail(_emailController.text.trim());
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(),
      child: Scaffold(
        backgroundColor: AuthTheme.background,
        body: SafeArea(
          child: BlocConsumer<LoginCubit, LoginState>(
            listener: (context, state) {
              if (state is LoginSuccess) {
                // Pop back to AuthGate; it will show RoleRouter for the session.
                Navigator.of(context).pop();
              }
              if (state is LoginFailure) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (context, state) {
              final isLoading = state is LoginLoading;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const AuthLogo(size: 40),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.notifications_none,
                            color: AuthTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Text('Welcome Back', style: AuthTheme.title),
                    const SizedBox(height: 8),
                    const Text(
                      'Authorize your secure voting session',
                      style: AuthTheme.subtitle,
                    ),
                    const SizedBox(height: 28),
                    const Text('VOTER EMAIL', style: AuthTheme.fieldLabel),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      style: AuthTheme.body,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: authInputDecoration(
                        hintText: 'name@university.edu',
                        prefixIcon: const Icon(
                          Icons.mail_outline,
                          color: AuthTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('SECURITY KEY', style: AuthTheme.fieldLabel),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      style: AuthTheme.body,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: authInputDecoration(
                        hintText: '••••••••',
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: AuthTheme.textSecondary,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AuthTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: _rememberEmail,
                      activeColor: AuthTheme.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Remember email on this device',
                        style: AuthTheme.subtitle,
                      ),
                      onChanged: (v) =>
                          setState(() => _rememberEmail = v ?? false),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Password reset coming soon'),
                            ),
                          );
                        },
                        child: const Text(
                          'Forgot Security Key?',
                          style: AuthTheme.link,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : AuthPrimaryButton(
                            trailingIcon: Icons.login,
                            onPressed: () async {
                              await _persistEmailPreference();
                              if (!context.mounted) return;
                              context.read<LoginCubit>().loginWithEmail(
                                email: _emailController.text,
                                password: _passwordController.text,
                              );
                            },
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                    const SizedBox(height: 20),
                    const AuthOrDivider(),
                    const SizedBox(height: 20),
                    isLoading
                        ? const SizedBox.shrink()
                        : AuthGoogleButton(
                            onPressed: () {
                              context.read<LoginCubit>().loginWithGoogle();
                            },
                          ),
                    const SizedBox(height: 24),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterPage(),
                          ),
                        ),
                        child: Text.rich(
                          TextSpan(
                            text: "Don't have an account? ",
                            style: AuthTheme.subtitle,
                            children: const [
                              TextSpan(text: 'Register', style: AuthTheme.link),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
