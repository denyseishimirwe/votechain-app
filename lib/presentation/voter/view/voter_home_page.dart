import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/election_model.dart';
import '../bloc/voter_home_cubit.dart';
import '../bloc/voter_home_state.dart';
import '../theme/voter_theme.dart';
import 'ballot_page.dart';
import 'qr_pass_page.dart';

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

  String get _greetingName {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'Voter';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoterTheme.background,
      body: SafeArea(
        child: BlocBuilder<VoterHomeCubit, VoterHomeState>(
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: VoterTheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: VoterTheme.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: VoterTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('VoteChain', style: VoterTheme.cardTitle),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Voter ID Pass',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const QrPassPage(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.qr_code_2,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: () =>
                            context.read<VoterHomeCubit>().loadElections(),
                        icon: const Icon(
                          Icons.refresh,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        icon: const Icon(
                          Icons.logout,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, VoterHomeState state) {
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
                style: FilledButton.styleFrom(
                  backgroundColor: VoterTheme.primary,
                ),
                onPressed: () => context.read<VoterHomeCubit>().loadElections(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is VoterHomeLoaded) {
      return RefreshIndicator(
        color: VoterTheme.primary,
        onRefresh: () => context.read<VoterHomeCubit>().loadElections(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('Hello $_greetingName', style: VoterTheme.pageTitle),
            const SizedBox(height: 8),
            const Text(
              'Cast your secure ballot in live campus elections.',
              style: VoterTheme.body,
            ),
            const SizedBox(height: 24),
            const Text('Available Elections', style: VoterTheme.sectionTitle),
            const SizedBox(height: 12),
            if (state.elections.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: VoterTheme.surface,
                  borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
                  border: Border.all(color: VoterTheme.border),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.how_to_vote_outlined,
                      size: 48,
                      color: VoterTheme.textMuted,
                    ),
                    SizedBox(height: 12),
                    Text('No live elections', style: VoterTheme.cardTitle),
                    SizedBox(height: 8),
                    Text(
                      'When an admin publishes an election, it will show up here.',
                      style: VoterTheme.body,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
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
      borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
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
            borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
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
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (alreadyVoted
                                  ? VoterTheme.accent
                                  : VoterTheme.primary)
                              .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alreadyVoted ? 'VOTED' : 'LIVE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: alreadyVoted
                            ? VoterTheme.accent
                            : VoterTheme.primary,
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
                style: VoterTheme.muted,
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: VoterTheme.primary,
                    foregroundColor: VoterTheme.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BallotPage(
                          electionId: election.electionId,
                          electionTitle: election.title,
                        ),
                      ),
                    );
                  },
                  child: Text(alreadyVoted ? 'View ballot' : 'Vote now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }
}
