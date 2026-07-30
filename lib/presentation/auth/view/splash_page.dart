import 'package:flutter/material.dart';
import '../theme/auth_theme.dart';
import 'login_page.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AuthTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AuthTheme.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 44,
                  color: AuthTheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              const Text('VoteChain', style: AuthTheme.title),
              const SizedBox(height: 10),
              Text(
                'SECURE · VERIFIED · TRUSTED',
                style: AuthTheme.fieldLabel.copyWith(letterSpacing: 2),
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AuthTheme.statusGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Network Active: Genesis Protocol',
                    style: AuthTheme.subtitle.copyWith(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AuthPrimaryButton(
                trailingIcon: Icons.arrow_forward,
                onPressed: () {
                  // Keep AuthGate on the stack so authStateChanges can route
                  // after sign-in (pushReplacement removed the gate).
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: const Text(
                  'Get Started',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'By proceeding, you agree to the decentralized governance protocol and secure voting standards.',
                textAlign: TextAlign.center,
                style: AuthTheme.subtitle.copyWith(
                  fontSize: 11,
                  color: AuthTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
