import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../theme/voter_theme.dart';

/// Figma Face Verification screen — uses device biometrics when available,
/// otherwise a confirm button (emulator / unsupported devices).
class FaceVerificationPage extends StatefulWidget {
  const FaceVerificationPage({super.key});

  @override
  State<FaceVerificationPage> createState() => _FaceVerificationPageState();
}

class _FaceVerificationPageState extends State<FaceVerificationPage> {
  final _auth = LocalAuthentication();
  bool _busy = false;
  String? _message;

  Future<void> _confirmIdentity() async {
    setState(() {
      _busy = true;
      _message = null;
    });

    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();

      if (canCheck || isSupported) {
        final ok = await _auth.authenticate(
          localizedReason:
              'Confirm your identity to cast your VoteChain ballot',
          options: const AuthenticationOptions(
            biometricOnly: false,
            stickyAuth: true,
          ),
        );
        if (!mounted) return;
        if (ok) {
          Navigator.of(context).pop(true);
          return;
        }
        setState(() => _message = 'Authentication cancelled. Try again.');
      } else {
        // Emulator / no biometrics — allow demo confirm.
        if (!mounted) return;
        Navigator.of(context).pop(true);
      }
    } on PlatformException catch (e) {
      setState(() => _message = e.message ?? 'Biometric check failed');
    } catch (e) {
      setState(() => _message = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
            if (_message != null) ...[
              const SizedBox(height: 16),
              Text(
                _message!,
                style: const TextStyle(color: VoterTheme.danger, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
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
                onPressed: _busy ? null : _confirmIdentity,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Confirm Identity & Cast Vote',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => Navigator.of(context).pop(false),
              child: const Text('Cancel', style: VoterTheme.body),
            ),
          ],
        ),
      ),
    );
  }
}
