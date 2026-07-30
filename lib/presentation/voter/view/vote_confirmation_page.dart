import 'package:flutter/material.dart';

import '../../../data/models/vote_model.dart';
import '../theme/voter_theme.dart';
import '../widgets/receipt_card.dart';
import 'voter_home_page.dart';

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
            const Icon(
              Icons.check_circle_outline,
              size: 72,
              color: VoterTheme.success,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your vote was recorded',
              style: VoterTheme.pageTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Keep this receipt as proof that your ballot was submitted. '
              'Your choice remains private.',
              style: VoterTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ReceiptCard(receiptHash: vote.receiptHash),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: VoterTheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const VoterHomePage(),
                  ),
                  (route) => false,
                );
              },
              child: const Text('Back to elections'),
            ),
          ],
        ),
      ),
    );
  }
}
