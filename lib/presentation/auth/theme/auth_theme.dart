import 'package:flutter/material.dart';

class AuthTheme {
  static const Color background = Color(0xFF0D1117);
  static const Color surface = Color(0xFF151B26);
  static const Color surfaceBorder = Color(0xFF243044);
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFF8B95A8);
  static const Color textMuted = Color(0xFF5C6678);
  static const Color inputFill = Color(0xFF111827);
  static const Color infoCardBg = Color(0xFF132033);
  static const Color statusGreen = Color(0xFF22C55E);

  static const double inputRadius = 12;
  static const double buttonRadius = 12;

  static const TextStyle fieldLabel = TextStyle(
    fontSize: 11,
    letterSpacing: 1.1,
    fontWeight: FontWeight.w600,
    color: textSecondary,
  );

  static const TextStyle title = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.2,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 14,
    color: textSecondary,
    height: 1.4,
  );

  static const TextStyle body = TextStyle(fontSize: 14, color: textPrimary);

  static const TextStyle link = TextStyle(
    fontSize: 14,
    color: primary,
    fontWeight: FontWeight.w600,
  );
}

class AuthLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const AuthLogo({super.key, this.size = 48, this.showWordmark = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AuthTheme.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AuthTheme.primary.withValues(alpha: 0.4)),
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: AuthTheme.primary,
            size: 28,
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 10),
          const Text(
            'VoteChain',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AuthTheme.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}

InputDecoration authInputDecoration({
  required String hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(color: AuthTheme.textMuted, fontSize: 14),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: AuthTheme.inputFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AuthTheme.inputRadius),
      borderSide: const BorderSide(color: AuthTheme.surfaceBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AuthTheme.inputRadius),
      borderSide: const BorderSide(color: AuthTheme.surfaceBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AuthTheme.inputRadius),
      borderSide: const BorderSide(color: AuthTheme.primary, width: 1.2),
    ),
  );
}

class AuthPrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Key? buttonKey;
  final IconData? trailingIcon;

  const AuthPrimaryButton({
    super.key,
    this.buttonKey,
    required this.onPressed,
    required this.child,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        key: buttonKey,
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AuthTheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthTheme.buttonRadius),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            if (trailingIcon != null) ...[
              const SizedBox(width: 8),
              Icon(trailingIcon, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class AuthGoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AuthGoogleButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AuthTheme.textPrimary,
          side: const BorderSide(color: AuthTheme.surfaceBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthTheme.buttonRadius),
          ),
        ),
        icon: const Icon(
          Icons.g_mobiledata,
          size: 28,
          color: AuthTheme.primary,
        ),
        label: const Text('Sign in with Google'),
      ),
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: AuthTheme.surfaceBorder)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text('OR', style: AuthTheme.fieldLabel),
        ),
        Expanded(child: Divider(color: AuthTheme.surfaceBorder)),
      ],
    );
  }
}

class AuthInfoCard extends StatelessWidget {
  final String title;
  final String body;

  const AuthInfoCard({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AuthTheme.infoCardBg,
        borderRadius: BorderRadius.circular(AuthTheme.inputRadius),
        border: Border.all(color: AuthTheme.surfaceBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AuthTheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: AuthTheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AuthTheme.body.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(body, style: AuthTheme.subtitle.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
