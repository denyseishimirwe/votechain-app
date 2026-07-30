import 'package:flutter/material.dart';

class AdminTheme {
  // Colors
  static const Color background = Color(0xFF0A0E17);
  static const Color surface = Color(0xFF131A2B);
  static const Color surfaceAlt = Color(0xFF0F1524);
  static const Color surfaceBorder = Color(0xFF212B41);
  static const Color primary = Color(0xFF2F7FFF);
  static const Color textPrimary = Color(0xFFF3F5F9);
  static const Color textSecondary = Color(0xFF8A93A8);
  static const Color textMuted = Color(0xFF5B6478);
  static const Color statusLive = Color(0xFF2F7FFF);
  static const Color statusScheduled = Color(0xFF94A3B8);
  static const Color statusClosed = Color(0xFFF59E0B);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color danger = Color(0xFFEF4444);
  static const Color inputFill = Color(0xFF0D1421);

  // Radii
  static const double cardRadius = 16;
  static const double inputRadius = 12;
  static const double pillRadius = 30;
  static const double badgeRadius = 8;

  // Text styles
  static const TextStyle sectionLabel = TextStyle(
    fontSize: 11,
    letterSpacing: 1,
    color: textSecondary,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle body = TextStyle(fontSize: 14, color: textPrimary);

  static const TextStyle mutedBody = TextStyle(
    fontSize: 13,
    color: textSecondary,
  );

  static const TextStyle pageEyebrow = TextStyle(
    fontSize: 12,
    color: textMuted,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle pageTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.2,
  );

  static const TextStyle pageSubtitle = TextStyle(
    fontSize: 14,
    color: textSecondary,
    height: 1.45,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: primary,
  );

  static const TextStyle fieldLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textSecondary,
  );
}

AppBar adminAppBar({required String title, List<Widget>? actions}) {
  return AppBar(
    title: Text(title, style: AdminTheme.cardTitle),
    backgroundColor: AdminTheme.background,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    actions: actions,
    iconTheme: const IconThemeData(color: AdminTheme.textPrimary),
  );
}

InputDecoration adminInputDecoration({required String labelText}) {
  return InputDecoration(
    labelText: labelText,
    labelStyle: AdminTheme.mutedBody,
    filled: true,
    fillColor: AdminTheme.inputFill,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      borderSide: const BorderSide(color: AdminTheme.surfaceBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      borderSide: const BorderSide(color: AdminTheme.surfaceBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      borderSide: const BorderSide(color: AdminTheme.primary, width: 1.2),
    ),
  );
}

InputDecoration adminFieldDecoration({String? hintText}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: AdminTheme.mutedBody,
    filled: true,
    fillColor: AdminTheme.inputFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      borderSide: const BorderSide(color: AdminTheme.surfaceBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      borderSide: const BorderSide(color: AdminTheme.surfaceBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      borderSide: const BorderSide(color: AdminTheme.primary, width: 1.2),
    ),
  );
}

class AdminSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const AdminSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AdminTheme.primary),
        const SizedBox(width: 8),
        Text(title, style: AdminTheme.sectionTitle),
        if (trailing != null) ...[const Spacer(), trailing!],
      ],
    );
  }
}

class AdminLabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const AdminLabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AdminTheme.fieldLabel),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class AdminInfoBanner extends StatelessWidget {
  final String message;

  const AdminInfoBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminTheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
        border: Border.all(color: AdminTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 16, color: AdminTheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AdminTheme.mutedBody.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const AdminCard({super.key, required this.child, this.padding, this.margin});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(AdminTheme.cardRadius),
        border: Border.all(color: AdminTheme.surfaceBorder),
      ),
      child: child,
    );
  }
}

class AdminStatusBadge extends StatelessWidget {
  final String status;

  const AdminStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final isLive = normalized == 'live';
    final isClosed = normalized == 'closed';
    final label = isLive
        ? 'LIVE'
        : isClosed
        ? 'COMPLETED'
        : 'SCHEDULED';
    final color = isLive
        ? AdminTheme.statusLive
        : isClosed
        ? AdminTheme.statusClosed
        : AdminTheme.statusScheduled;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AdminTheme.badgeRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminPrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const AdminPrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AdminTheme.primary,
        foregroundColor: AdminTheme.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminTheme.pillRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      child: child,
    );
  }
}

class AdminSecondaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const AdminSecondaryButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AdminTheme.textPrimary,
        side: const BorderSide(color: AdminTheme.surfaceBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminTheme.pillRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      child: child,
    );
  }
}

class AdminDangerButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Widget? icon;

  const AdminDangerButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: AdminTheme.danger,
      side: const BorderSide(color: AdminTheme.danger),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.pillRadius),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    );

    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        style: style,
        icon: icon!,
        label: child,
      );
    }

    return OutlinedButton(onPressed: onPressed, style: style, child: child);
  }
}
