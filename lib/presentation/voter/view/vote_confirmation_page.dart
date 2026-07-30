import 'package:flutter/material.dart';

import '../../../data/models/vote_model.dart';
import '../theme/voter_theme.dart';
import '../widgets/receipt_card.dart';

class VoteConfirmationPage extends StatelessWidget {
  const VoteConfirmationPage({super.key, required this.vote});

  final VoteModel vote;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoterTheme.background,
      appBar: VoterTheme.appBar(title: 'Vote confirmed'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: VoterTheme.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 48,
                color: VoterTheme.success,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Vote Recorded!',
              style: VoterTheme.pageTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your ballot was submitted securely. Keep this receipt as proof — '
              'your choice remains private.',
              style: VoterTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ReceiptCard(receiptHash: vote.receiptHash),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: VoterTheme.primary,
                foregroundColor: VoterTheme.textPrimary,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () {
                // Keep AuthGate on the stack — pop back to voter home.
                Navigator.of(context).pop();
              },
              child: const Text(
                'Back to elections',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
