import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/auditor_theme.dart';
import 'audit_log_page.dart';
import 'export_report_page.dart';
import 'verify_receipt_page.dart';

/// Auditor shell with Figma bottom nav.
/// Results tab → Audit Log (cryptographic integrity view).
class AuditorHomePage extends StatefulWidget {
  const AuditorHomePage({super.key});

  @override
  State<AuditorHomePage> createState() => _AuditorHomePageState();
}

class _AuditorHomePageState extends State<AuditorHomePage> {
  int _navIndex = 0;

  void _openProfile() {
    final user = FirebaseAuth.instance.currentUser;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AuditorTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Auditor profile', style: AuditorTheme.cardTitle),
                const SizedBox(height: 16),
                Text(
                  user?.email ?? 'No email',
                  style: AuditorTheme.body,
                ),
                const SizedBox(height: 4),
                const Text('Role: auditor', style: AuditorTheme.muted),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      FirebaseAuth.instance.signOut();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AuditorTheme.primary,
                      foregroundColor: AuditorTheme.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Sign out'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onNavTap(int index) {
    if (index == 3) {
      _openProfile();
      return;
    }
    setState(() => _navIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuditorTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            const _AuditorHeader(),
            Expanded(
              child: IndexedStack(
                index: _navIndex,
                children: const [
                  _AuditorHomeTab(),
                  VerifyReceiptPage(embedded: true),
                  AuditLogPage(embedded: true),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _AuditorBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

class _AuditorHeader extends StatelessWidget {
  const _AuditorHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AuditorTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AuditorTheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 18,
              color: AuditorTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          const Text('VoteChain', style: AuditorTheme.cardTitle),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: AuditorTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditorHomeTab extends StatelessWidget {
  const _AuditorHomeTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Text('Auditor Dashboard', style: AuditorTheme.pageTitle),
        const SizedBox(height: 8),
        const Text(
          'Monitor integrity, verify receipts, and export audit reports.',
          style: AuditorTheme.pageSubtitle,
        ),
        const SizedBox(height: 24),
        _HomeTile(
          icon: Icons.fact_check_outlined,
          title: 'Verify Receipt',
          subtitle: 'Check a voter receipt hash against the ledger.',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VerifyReceiptPage()),
            );
          },
        ),
        const SizedBox(height: 12),
        _HomeTile(
          icon: Icons.history,
          title: 'Audit Log',
          subtitle: 'Browse cryptographic voter activity in real time.',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuditLogPage()),
            );
          },
        ),
        const SizedBox(height: 12),
        _HomeTile(
          icon: Icons.ios_share_outlined,
          title: 'Export Report',
          subtitle: 'Generate a demo integrity report for review.',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExportReportPage()),
            );
          },
        ),
      ],
    );
  }
}

class _HomeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AuditorTheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AuditorTheme.surfaceBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AuditorTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AuditorTheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AuditorTheme.cardTitle),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AuditorTheme.muted),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AuditorTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuditorBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _AuditorBottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.how_to_vote_outlined, 'Vote'),
      (Icons.bar_chart_outlined, 'Results'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AuditorTheme.surface,
        border: Border(top: BorderSide(color: AuditorTheme.surfaceBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final (icon, label) = items[index];
              final isActive = index == currentIndex;

              return InkWell(
                onTap: () => onTap(index),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: isActive
                            ? const BoxDecoration(
                                color: AuditorTheme.primary,
                                shape: BoxShape.circle,
                              )
                            : null,
                        child: Icon(
                          icon,
                          size: 22,
                          color: isActive
                              ? AuditorTheme.textPrimary
                              : AuditorTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          color: isActive
                              ? AuditorTheme.primary
                              : AuditorTheme.textSecondary,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
