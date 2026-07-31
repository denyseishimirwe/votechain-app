import 'package:flutter/material.dart';

import '../theme/voter_theme.dart';

/// Demo Face Verification screen — Continue always succeeds.
/// Real biometrics can be wired later for the presentation explanation.
class FaceVerificationPage extends StatelessWidget {
  const FaceVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoterTheme.background,
      appBar: VoterTheme.appBar(title: 'Face Verification'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            const Spacer(flex: 1),
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: VoterTheme.primary, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: VoterTheme.primary.withValues(alpha: 0.25),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: VoterTheme.surface,
                  border: Border.all(color: VoterTheme.border),
                ),
                child: const Icon(
                  Icons.face_retouching_natural,
                  size: 88,
                  color: VoterTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Face Verification',
              style: VoterTheme.pageTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Ensuring the integrity of your digital ballot with biometric security.',
              style: VoterTheme.body,
              textAlign: TextAlign.center,
            ),
            const Spacer(flex: 2),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: VoterTheme.primary,
                  foregroundColor: VoterTheme.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel', style: VoterTheme.body),
            ),
          ],
        ),
      ),
    );
  }
}
