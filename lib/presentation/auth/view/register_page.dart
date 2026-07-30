import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/register_cubit.dart';
import '../bloc/register_state.dart';
import '../theme/auth_theme.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterCubit(),
      child: Scaffold(
        backgroundColor: AuthTheme.background,
        body: SafeArea(
          child: BlocConsumer<RegisterCubit, RegisterState>(
            listener: (context, state) {
              if (state is RegisterSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account created successfully')),
                );
                Navigator.pop(context);
              }
              if (state is RegisterFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    key: const Key('register_validation_snackbar'),
                    content: Text(state.message),
                  ),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is RegisterLoading;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AuthTheme.textPrimary,
                          ),
                        ),
                        const AuthLogo(size: 36, showWordmark: true),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Create Account', style: AuthTheme.title),
                    const SizedBox(height: 8),
                    const Text(
                      'Join the secure digital democracy. Your identity is verified for trusted campus elections.',
                      style: AuthTheme.subtitle,
                    ),
                    const SizedBox(height: 24),
                    const Text('FULL NAME', style: AuthTheme.fieldLabel),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _fullNameController,
                      style: AuthTheme.body,
                      textInputAction: TextInputAction.next,
                      decoration: authInputDecoration(
                        hintText: 'Enter your full legal name',
                        prefixIcon: const Icon(
                          Icons.person_outline,
                          color: AuthTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'INSTITUTIONAL EMAIL',
                      style: AuthTheme.fieldLabel,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      style: AuthTheme.body,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: authInputDecoration(
                        hintText: 'student@university.edu',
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
                    const SizedBox(height: 20),
                    const AuthInfoCard(
                      title: 'End-to-End Verifiable',
                      body:
                          'Your registration is stored securely so your vote can remain anonymous yet verifiable.',
                    ),
                    const SizedBox(height: 24),
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : AuthPrimaryButton(
                            buttonKey: const Key('register_submit_button'),
                            trailingIcon: Icons.arrow_forward,
                            onPressed: () {
                              context.read<RegisterCubit>().register(
                                fullName: _fullNameController.text,
                                email: _emailController.text,
                                password: _passwordController.text,
                              );
                            },
                            child: const Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        ),
                        child: Text.rich(
                          TextSpan(
                            text: 'Already have an account? ',
                            style: AuthTheme.subtitle,
                            children: const [
                              TextSpan(text: 'Log in', style: AuthTheme.link),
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
