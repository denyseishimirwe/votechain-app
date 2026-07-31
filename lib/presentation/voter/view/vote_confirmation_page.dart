import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/services/preferences_service.dart';
import '../../../core/services/receipt_pdf_service.dart';
import '../../../data/models/vote_model.dart';
import '../theme/voter_theme.dart';
import '../widgets/receipt_card.dart';

class VoteConfirmationPage extends StatefulWidget {
  const VoteConfirmationPage({super.key, required this.vote});

  final VoteModel vote;

  @override
  State<VoteConfirmationPage> createState() => _VoteConfirmationPageState();
}

class _VoteConfirmationPageState extends State<VoteConfirmationPage> {
  bool _downloading = false;
  bool _savingLocal = false;

  @override
  void initState() {
    super.initState();
    _autoSaveReceiptIfEnabled();
  }

  Future<void> _autoSaveReceiptIfEnabled() async {
    final prefs = PreferencesService.instance;
    if (await prefs.getSaveReceiptsLocally()) {
      await prefs.setLastReceiptHash(widget.vote.receiptHash);
    }
  }

  Future<void> _saveReceiptLocally() async {
    if (_savingLocal) return;
    setState(() => _savingLocal = true);
    try {
      final prefs = PreferencesService.instance;
      await prefs.setSaveReceiptsLocally(true);
      await prefs.setLastReceiptHash(widget.vote.receiptHash);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt saved on this device')),
      );
    } finally {
      if (mounted) setState(() => _savingLocal = false);
    }
  }

  Future<void> _downloadPdf() async {
    if (_downloading) return;
    setState(() => _downloading = true);

    try {
      final bytes = await const ReceiptPdfService().build(widget.vote);
      final name =
          'votechain_receipt_${widget.vote.voteId.isNotEmpty ? widget.vote.voteId : DateTime.now().millisecondsSinceEpoch}.pdf';

      await Printing.sharePdf(
        bytes: Uint8List.fromList(bytes),
        filename: name,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create PDF: $e')),
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061423),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: VoterTheme.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 52,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Vote Recorded!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your digital ballot has been cryptographically sealed and submitted to the blockchain.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: VoterTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              ReceiptCard(receiptHash: widget.vote.receiptHash),
              const SizedBox(height: 16),
              const Text(
                'Save your receipt to verify your vote once the polls close.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: VoterTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: VoterTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.home_outlined, size: 20),
                  label: const Text(
                    'Back to Home',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _downloading ? null : _downloadPdf,
                icon: _downloading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.download_outlined,
                        size: 18,
                        color: VoterTheme.primary,
                      ),
                label: Text(
                  _downloading ? 'Preparing PDF…' : 'Download PDF Receipt',
                  style: const TextStyle(
                    color: VoterTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _savingLocal ? null : _saveReceiptLocally,
                icon: const Icon(
                  Icons.bookmark_outline,
                  size: 18,
                  color: VoterTheme.primary,
                ),
                label: Text(
                  _savingLocal ? 'Saving…' : 'Save Receipt on Device',
                  style: const TextStyle(
                    color: VoterTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(flex: 3),
              const Text(
                'SECURE & VERIFIED VOTING',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                  color: VoterTheme.textMuted,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
