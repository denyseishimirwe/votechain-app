import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/election_results_cubit.dart';
import '../bloc/election_results_state.dart';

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
      appBar: AppBar(
        title: Text(electionTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh results',
            onPressed: () =>
                context.read<ElectionResultsCubit>().loadResults(),
          ),
        ],
      ),
      body: BlocConsumer<ElectionResultsCubit, ElectionResultsState>(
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
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Failed to load results', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ElevatedButton(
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
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.lock_outline),
                          label: const Text('Close Election'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => _confirmClose(context),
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
            child:
                const Text('Close', style: TextStyle(color: Colors.red)),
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
    return Container(
      width: double.infinity,
      color: isLive ? Colors.green.shade100 : Colors.grey.shade200,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Icon(
            isLive ? Icons.circle : Icons.lock,
            size: 12,
            color: isLive ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            isLive ? 'Election is LIVE' : 'Election is CLOSED',
            style: TextStyle(
              color: isLive ? Colors.green.shade800 : Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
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
          Icon(Icons.how_to_vote_outlined,
              size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No votes yet',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Results will appear here once voters submit their ballots.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.grey.shade500),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Total votes: ${state.totalVotes}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        ...state.results.map((r) {
          final pct = r.percentage(state.totalVotes);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          r.candidate.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '${r.voteCount} vote${r.voteCount == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: pct,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(pct * 100).toStringAsFixed(1)}%',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
