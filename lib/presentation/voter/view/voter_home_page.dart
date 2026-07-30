import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/election_model.dart';
import '../bloc/voter_home_cubit.dart';
import '../bloc/voter_home_state.dart';
import '../theme/voter_theme.dart';
import 'ballot_page.dart';

class VoterHomePage extends StatelessWidget {
  const VoterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoterHomeCubit()..loadElections(),
      child: const VoterHomeView(),
    );
  }
}

/// Exposed for widget tests — body without creating a new Cubit.
class VoterHomeView extends StatelessWidget {
  const VoterHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoterTheme.background,
      appBar: VoterTheme.appBar(
        title: 'VoteChain',
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => context.read<VoterHomeCubit>().loadElections(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<VoterHomeCubit, VoterHomeState>(
        builder: (context, state) {
          if (state is VoterHomeLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is VoterHomeError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: VoterTheme.danger,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load elections',
                      style: VoterTheme.sectionTitle,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.message,
                      style: VoterTheme.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          context.read<VoterHomeCubit>().loadElections(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is VoterHomeLoaded) {
            if (state.elections.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.how_to_vote_outlined,
                        size: 56,
                        color: VoterTheme.textSecondary,
                      ),
                      SizedBox(height: 12),
                      Text('No live elections', style: VoterTheme.sectionTitle),
                      SizedBox(height: 8),
                      Text(
                        'When an admin publishes an election, it will show up here.',
                        style: VoterTheme.body,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<VoterHomeCubit>().loadElections(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  const Text('Live elections', style: VoterTheme.pageTitle),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose an election to cast your ballot.',
                    style: VoterTheme.body,
                  ),
                  const SizedBox(height: 16),
                  ...state.elections.map(
                    (election) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ElectionCard(
                        election: election,
                        alreadyVoted: state.votedElectionIds.contains(
                          election.electionId,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ElectionCard extends StatelessWidget {
  const _ElectionCard({required this.election, required this.alreadyVoted});

  final ElectionModel election;
  final bool alreadyVoted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: VoterTheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BallotPage(
                electionId: election.electionId,
                electionTitle: election.title,
              ),
            ),
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: VoterTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(election.title, style: VoterTheme.cardTitle),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: alreadyVoted
                          ? VoterTheme.primarySoft
                          : const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alreadyVoted ? 'VOTED' : 'LIVE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: alreadyVoted
                            ? VoterTheme.primary
                            : VoterTheme.success,
                      ),
                    ),
                  ),
                ],
              ),
              if (election.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  election.description,
                  style: VoterTheme.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Ends ${_formatDate(election.endDate)}',
                style: VoterTheme.body,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
