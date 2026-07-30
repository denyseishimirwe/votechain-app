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
      appBar: adminAppBar(
        title: electionTitle,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AdminTheme.textPrimary),
            tooltip: 'Refresh results',
            onPressed: () => context.read<ElectionResultsCubit>().loadResults(),
          ),
        ],
      ),
      body: BlocConsumer<ElectionResultsCubit, ElectionResultsState>(
        listener: (context, state) {
          if (state is ElectionResultsError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error: ${state.message}')));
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
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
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
            final isClosed = state.electionStatus == 'closed';

            return Column(
              children: [
                _StatusBanner(status: state.electionStatus),
                Expanded(
                  child: state.totalVotes == 0
                      ? _EmptyVotesState(electionTitle: electionTitle)
                      : _ResultsList(state: state),
                ),
                if (!isClosed)
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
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
    );
  }

  Future<void> _confirmClose(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Close Election?'),
        content: const Text(
          'This will stop accepting new votes and mark the election as closed. This action cannot be undone.',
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

class _StatusBanner extends StatelessWidget {
  final String status;

  const _StatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    final isLive = status == 'live';
    final bgColor = isLive
        ? AdminTheme.statusLive.withValues(alpha: 0.15)
        : AdminTheme.statusClosed.withValues(alpha: 0.15);
    final textColor = isLive ? AdminTheme.statusLive : AdminTheme.statusClosed;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AdminTheme.badgeRadius),
        border: Border.all(color: textColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(isLive ? Icons.circle : Icons.lock, size: 12, color: textColor),
          const SizedBox(width: 8),
          Text(
            isLive ? 'Election is LIVE' : 'Election is CLOSED',
            style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.how_to_vote_outlined,
            size: 64,
            color: AdminTheme.textMuted,
          ),
          const SizedBox(height: 16),
          const Text('No votes yet', style: AdminTheme.cardTitle),
          const SizedBox(height: 8),
          const Text(
            'Results will appear here once voters submit their ballots.',
            style: AdminTheme.mutedBody,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  final ElectionResultsLoaded state;

  const _ResultsList({required this.state});

  @override
  Widget build(BuildContext context) {
    final topVoteCount = state.results.isEmpty
        ? 0
        : state.results.first.voteCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Total votes: ${state.totalVotes}',
          style: AdminTheme.body.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const Text('Vote Breakdown', style: AdminTheme.sectionLabel),
        const SizedBox(height: 12),
        if (state.results.isNotEmpty && topVoteCount > 0) ...[
          AdminCard(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LEADING', style: AdminTheme.sectionLabel),
                const SizedBox(height: 8),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AdminTheme.primary.withValues(
                        alpha: 0.2,
                      ),
                      child: Text(
                        state.results.first.candidate.name.isNotEmpty
                            ? state.results.first.candidate.name[0]
                                  .toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AdminTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.results.first.candidate.name,
                            style: AdminTheme.cardTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(state.results.first.percentage(state.totalVotes) * 100).toStringAsFixed(1)}% · ${state.results.first.voteCount} votes',
                            style: AdminTheme.mutedBody,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: state.results.first.percentage(state.totalVotes),
                    minHeight: 8,
                    backgroundColor: AdminTheme.surfaceAlt,
                    color: AdminTheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
        ...state.results.asMap().entries.map((entry) {
          final index = entry.key;
          final r = entry.value;
          final pct = r.percentage(state.totalVotes);
          final progressColor = r.voteCount == topVoteCount && topVoteCount > 0
              ? AdminTheme.primary
              : AdminTheme.textMuted;

          return AdminCard(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AdminTheme.surfaceAlt,
                              borderRadius: BorderRadius.circular(
                                AdminTheme.badgeRadius,
                              ),
                              border: Border.all(
                                color: AdminTheme.surfaceBorder,
                              ),
                            ),
                            child: Text(
                              '${index + 1}',
                              style: AdminTheme.mutedBody.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              r.candidate.name,
                              style: AdminTheme.cardTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${r.voteCount} vote${r.voteCount == 1 ? '' : 's'}',
                      style: AdminTheme.body,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: pct,
                  minHeight: 8,
                  backgroundColor: AdminTheme.surfaceAlt,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  borderRadius: BorderRadius.circular(999),
                ),
                const SizedBox(height: 6),
                Text(
                  '${(pct * 100).toStringAsFixed(1)}%',
                  style: AdminTheme.mutedBody,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
