import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/voter_theme.dart';

class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.receiptHash});

  final String receiptHash;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VoterTheme.surface,
        borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
        border: Border.all(color: VoterTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('RECEIPT ID', style: VoterTheme.muted),
          const SizedBox(height: 8),
          Text(
            receiptHash,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.45,
              color: VoterTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: receiptHash));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Receipt copied')),
                  );
                }
              },
              icon: const Icon(Icons.copy, size: 18, color: VoterTheme.primary),
              label: const Text(
                'Copy',
                style: TextStyle(color: VoterTheme.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
