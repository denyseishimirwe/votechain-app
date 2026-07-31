import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/election_results_cubit.dart';
import '../bloc/election_results_state.dart';
import '../theme/admin_theme.dart';

class ElectionResultsPage extends StatelessWidget {
  final String electionId;
  final String electionTitle;

  const ElectionResultsPage({
    super.key,
    required this.electionId,
    required this.electionTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ElectionResultsCubit(electionId: electionId),
      child: ElectionResultsView(electionTitle: electionTitle),
    );
  }
}

/// Exposed for widget testing — wraps the Scaffold body.
/// In normal usage, prefer [ElectionResultsPage] which sets up the Cubit.
class ElectionResultsView extends StatelessWidget {
  final String electionTitle;

  const ElectionResultsView({super.key, required this.electionTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: SafeArea(
        child: BlocConsumer<ElectionResultsCubit, ElectionResultsState>(
          listener: (context, state) {
            if (state is ElectionResultsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.message}')),
              );
            }
          },
          builder: (context, state) {
            if (state is ElectionResultsLoading || state is ElectionClosing) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ElectionResultsError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text('Failed to load results', style: AdminTheme.cardTitle),
                    const SizedBox(height: 8),
                    AdminSecondaryButton(
                      onPressed: () =>
                          context.read<ElectionResultsCubit>().loadResults(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is ElectionResultsLoaded) {
              final isClosed = state.electionStatus.toLowerCase() == 'closed';

              return Column(
                children: [
                  _ResultsHeader(
                    onBack: () => Navigator.maybePop(context),
                    onRefresh: () =>
                        context.read<ElectionResultsCubit>().loadResults(),
                  ),
                  Expanded(
                    child: state.totalVotes == 0
                        ? _EmptyVotesState(electionTitle: electionTitle)
                        : _ResultsBody(
                            electionTitle: electionTitle,
                            state: state,
                          ),
                  ),
                  if (!isClosed)
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: AdminDangerButton(
                            icon: const Icon(Icons.lock_outline),
                            onPressed: () => _confirmClose(context),
                            child: const Text('Close Election'),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Future<void> _confirmClose(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminTheme.surface,
        title: const Text(
          'Close Election?',
          style: TextStyle(color: AdminTheme.textPrimary),
        ),
        content: const Text(
          'This will stop accepting new votes and mark the election as closed. This action cannot be undone.',
          style: TextStyle(color: AdminTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Close', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ElectionResultsCubit>().closeElection();
    }
  }
}

class _ResultsHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  const _ResultsHeader({required this.onBack, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: AdminTheme.textSecondary,
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AdminTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AdminTheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 16,
              color: AdminTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          const Text('VoteChain', style: AdminTheme.cardTitle),
          const Spacer(),
          IconButton(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh, color: AdminTheme.textSecondary),
            tooltip: 'Refresh results',
          ),
        ],
      ),
    );
  }
}

class _EmptyVotesState extends StatelessWidget {
  final String electionTitle;

  const _EmptyVotesState({required this.electionTitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('empty_votes_state'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.how_to_vote_outlined,
              size: 64,
              color: AdminTheme.textMuted,
            ),
            const SizedBox(height: 16),
            Text(electionTitle, style: AdminTheme.cardTitle),
            const SizedBox(height: 8),
            const Text('No votes yet', style: AdminTheme.pageTitle),
            const SizedBox(height: 8),
            const Text(
              'Results will appear here once voters submit their ballots.',
              style: AdminTheme.mutedBody,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsBody extends StatelessWidget {
  final String electionTitle;
  final ElectionResultsLoaded state;

  const _ResultsBody({required this.electionTitle, required this.state});

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  String _shortName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) return name;
    return '${parts.first[0]}. ${parts.last}';
  }

  @override
  Widget build(BuildContext context) {
    final isClosed = state.electionStatus.toLowerCase() == 'closed';
    final winner = state.results.isNotEmpty ? state.results.first : null;
    final winnerPct = winner == null
        ? 0.0
        : winner.percentage(state.totalVotes) * 100;
    final participation = state.participationPercent;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AdminTheme.accentOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AdminTheme.accentOrange.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isClosed ? Icons.lock_outline : Icons.circle,
                  size: 14,
                  color: AdminTheme.accentOrange,
                ),
                const SizedBox(width: 8),
                Text(
                  isClosed ? 'Election Closed' : 'Election Live',
                  style: const TextStyle(
                    color: AdminTheme.accentOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          electionTitle,
          textAlign: TextAlign.center,
          style: AdminTheme.pageTitle.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 8),
        const Text(
          'Results verified via cryptographic proof on the VoteChain network.',
          textAlign: TextAlign.center,
          style: AdminTheme.pageSubtitle,
        ),
        if (winner != null) ...[
          const SizedBox(height: 28),
          _WinnerCard(
            name: winner.candidate.name,
            photoUrl: winner.candidate.photoUrl,
            percentage: winnerPct,
            voteCount: winner.voteCount,
            formatNumber: _formatNumber,
          ),
        ],
        const SizedBox(height: 20),
        _BreakdownCard(
          results: state.results,
          totalVotes: state.totalVotes,
          shortName: _shortName,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Participation',
                value: participation != null
                    ? '${participation.toStringAsFixed(1)}%'
                    : '—',
                progress: participation != null
                    ? (participation / 100).clamp(0.0, 1.0)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Total Turnout',
                value: _formatNumber(state.totalVotes),
                valueColor: AdminTheme.accentOrange,
                subtitle: state.totalEligibleVoters != null
                    ? 'Eligible: ${_formatNumber(state.totalEligibleVoters!)} students'
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ...state.results.asMap().entries.map((entry) {
          final index = entry.key;
          final r = entry.value;
          final pct = r.percentage(state.totalVotes) * 100;
          final isWinner = index == 0 && r.voteCount > 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _CandidateRow(
              rank: index + 1,
              name: r.candidate.name,
              subtitle: r.candidate.manifesto.isNotEmpty
                  ? r.candidate.manifesto
                  : 'Candidate',
              votes: _formatNumber(r.voteCount),
              share: '${pct.toStringAsFixed(1)}% share',
              isWinner: isWinner,
            ),
          );
        }),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Audit log demo — open the Auditor role for full logs.',
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AdminTheme.textPrimary,
              side: const BorderSide(color: AdminTheme.surfaceBorder),
              backgroundColor: AdminTheme.surface,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
              ),
            ),
            icon: const Icon(
              Icons.shield_outlined,
              color: AdminTheme.primary,
              size: 20,
            ),
            label: const Text(
              'View Cryptographic Audit Log',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _WinnerCard extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double percentage;
  final int voteCount;
  final String Function(int) formatNumber;

  const _WinnerCard({
    required this.name,
    required this.photoUrl,
    required this.percentage,
    required this.voteCount,
    required this.formatNumber,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AdminTheme.accentOrange, width: 3),
          ),
          child: CircleAvatar(
            radius: 48,
            backgroundColor: AdminTheme.surface,
            backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
            child: photoUrl.isEmpty
                ? Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.textPrimary,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'ELECTED REPRESENTATIVE',
          style: TextStyle(
            color: AdminTheme.accentOrange,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AdminTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Winning with a majority of ${percentage.toStringAsFixed(1)}% of all cast ballots.',
          textAlign: TextAlign.center,
          style: AdminTheme.pageSubtitle,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _Chip(
              icon: Icons.verified_outlined,
              label: 'VERIFIED HASH',
            ),
            _Chip(
              icon: Icons.how_to_vote_outlined,
              label: '${formatNumber(voteCount)} VOTES',
            ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AdminTheme.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AdminTheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AdminTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final List<CandidateResult> results;
  final int totalVotes;
  final String Function(String) shortName;

  const _BreakdownCard({
    required this.results,
    required this.totalVotes,
    required this.shortName,
  });

  @override
  Widget build(BuildContext context) {
    final maxVotes = results.isEmpty
        ? 1
        : results.map((r) => r.voteCount).reduce((a, b) => a > b ? a : b);
    final safeMax = maxVotes == 0 ? 1 : maxVotes;

    return AdminCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart, size: 18, color: AdminTheme.primary),
              SizedBox(width: 8),
              Text('Voter Breakdown', style: AdminTheme.cardTitle),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final r in results.take(5)) ...[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: (r.voteCount / safeMax).clamp(
                                0.05,
                                1.0,
                              ),
                              widthFactor: 0.55,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AdminTheme.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          shortName(r.candidate.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AdminTheme.mutedBody.copyWith(fontSize: 11),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final String? subtitle;
  final double? progress;

  const _StatTile({
    required this.label,
    required this.value,
    this.valueColor,
    this.subtitle,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AdminTheme.mutedBody.copyWith(fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AdminTheme.textPrimary,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: AdminTheme.surfaceAlt,
                color: AdminTheme.primary,
              ),
            ),
          ],
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!, style: AdminTheme.mutedBody.copyWith(fontSize: 11)),
          ],
        ],
      ),
    );
  }
}

class _CandidateRow extends StatelessWidget {
  final int rank;
  final String name;
  final String subtitle;
  final String votes;
  final String share;
  final bool isWinner;

  const _CandidateRow({
    required this.rank,
    required this.name,
    required this.subtitle,
    required this.votes,
    required this.share,
    required this.isWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rank.toString().padLeft(2, '0'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isWinner ? AdminTheme.accentOrange : AdminTheme.textMuted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (isWinner) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle,
                      size: 18,
                      color: AdminTheme.accentOrange,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: AdminTheme.mutedBody),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$votes votes',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(share, style: AdminTheme.mutedBody.copyWith(fontSize: 12)),
          ],
        ),
      ],
    );
  }
}
