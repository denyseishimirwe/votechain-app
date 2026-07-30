import 'package:flutter/material.dart';

import '../../../data/models/candidate_model.dart';
import '../theme/voter_theme.dart';

class CandidateTile extends StatelessWidget {
  const CandidateTile({
    super.key,
    required this.candidate,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final CandidateModel candidate;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: selected
            ? VoterTheme.primary.withValues(alpha: 0.12)
            : VoterTheme.surface,
        borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
              border: Border.all(
                color: selected ? VoterTheme.primary : VoterTheme.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: VoterTheme.surfaceAlt,
                  child: Text(
                    candidate.name.isNotEmpty
                        ? candidate.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: VoterTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(candidate.name, style: VoterTheme.cardTitle),
                      if (candidate.manifesto.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          candidate.manifesto,
                          style: VoterTheme.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? VoterTheme.primary
                      : VoterTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
