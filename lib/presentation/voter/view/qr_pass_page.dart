import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/voter_theme.dart';

/// Figma Voter ID Pass — QR encodes voter identity for demo display.
class QrPassPage extends StatelessWidget {
  const QrPassPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : (user?.email?.split('@').first ?? 'VoteChain Voter');
    final email = user?.email ?? 'unknown';
    final uid = user?.uid ?? 'unsigned';
    final payload =
        'VoteChain|uid=$uid|email=$email|name=$name|issued=${DateTime.now().toIso8601String()}';

    return Scaffold(
      backgroundColor: VoterTheme.background,
      appBar: VoterTheme.appBar(title: 'Your Voter ID Pass'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          children: [
            const Text(
              'Your Voter ID Pass',
              style: VoterTheme.pageTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Show this pass at polling checkpoints. Your ballot choice is never stored in the QR.',
              style: VoterTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: VoterTheme.surface,
                borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
                border: Border.all(color: VoterTheme.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data: payload,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(name, style: VoterTheme.cardTitle),
                  const SizedBox(height: 4),
                  Text(email, style: VoterTheme.body),
                  const SizedBox(height: 8),
                  Text(
                    'Campus ID · ${uid.length > 8 ? uid.substring(0, 8) : uid}',
                    style: VoterTheme.muted,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Exp. ${_formatMonthYear(DateTime.now().add(const Duration(days: 365)))}',
                    style: VoterTheme.muted,
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: VoterTheme.primary,
                  foregroundColor: VoterTheme.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: payload));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pass details copied to clipboard'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.save_alt_outlined, size: 20),
                label: const Text(
                  'Save Pass',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMonthYear(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
