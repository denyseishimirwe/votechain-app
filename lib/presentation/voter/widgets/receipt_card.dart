import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/voter_theme.dart';

class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.receiptHash});

  final String receiptHash;

  String get _displayHash {
    if (receiptHash.isEmpty) return '—';
    // Prefer a short display form when the hash is a long SHA string.
    if (receiptHash.length > 18 && !receiptHash.startsWith('#')) {
      return '#${receiptHash.substring(0, 8).toUpperCase()}';
    }
    return receiptHash.startsWith('#') ? receiptHash : '#$receiptHash';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: VoterTheme.surface,
        borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
        border: Border.all(color: VoterTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RECEIPT HASH',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w600,
              color: VoterTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  _displayHash,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: VoterTheme.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Copy receipt',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: receiptHash));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Receipt copied')),
                    );
                  }
                },
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: VoterTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
