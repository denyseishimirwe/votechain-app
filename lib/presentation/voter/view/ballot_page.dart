import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/ballot_cubit.dart';
import '../bloc/ballot_state.dart';
import '../theme/voter_theme.dart';
import '../widgets/candidate_tile.dart';
import 'face_verification_page.dart';
import 'vote_confirmation_page.dart';

class BallotPage extends StatelessWidget {
  const BallotPage({
    super.key,
    required this.electionId,
    required this.electionTitle,
  });

  final String electionId;
  final String electionTitle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BallotCubit(electionId: electionId)..loadBallot(),
      child: BallotView(electionTitle: electionTitle),
    );
  }
}

class BallotView extends StatelessWidget {
  const BallotView({super.key, required this.electionTitle});

  final String electionTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoterTheme.background,
      appBar: VoterTheme.appBar(title: electionTitle),
      body: BlocConsumer<BallotCubit, BallotState>(
        listener: (context, state) {
          if (state is BallotError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
          if (state is BallotSuccess) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => VoteConfirmationPage(vote: state.vote),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is BallotLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is BallotError) {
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
                      onPressed: () => context.read<BallotCubit>().loadBallot(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is BallotReady || state is BallotSubmitting) {
            final election = state is BallotReady
                ? state.election
                : (state as BallotSubmitting).election;
            final candidates = state is BallotReady
                ? state.candidates
                : (state as BallotSubmitting).candidates;
            final selectedId = state is BallotReady
                ? state.selectedCandidateId
                : (state as BallotSubmitting).selectedCandidateId;
            final alreadyVoted = state is BallotReady
                ? state.alreadyVoted
                : false;
            final submitting = state is BallotSubmitting;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    children: [
                      Text(election.title, style: VoterTheme.pageTitle),
                      const SizedBox(height: 8),
                      Text(
                        alreadyVoted
                            ? 'You already voted in this election.'
                            : 'Select one candidate, then submit your ballot.',
                        style: VoterTheme.body,
                      ),
                      if (election.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(election.description, style: VoterTheme.body),
                      ],
                      const SizedBox(height: 24),
                      const Text('Candidates', style: VoterTheme.sectionTitle),
                      const SizedBox(height: 12),
                      if (candidates.isEmpty)
                        const Text(
                          'No candidates have been added yet.',
                          style: VoterTheme.body,
                        )
                      else
                        ...candidates.map(
                          (candidate) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CandidateTile(
                              candidate: candidate,
                              selected: selectedId == candidate.candidateId,
                              enabled: !alreadyVoted && !submitting,
                              onTap: () => context
                                  .read<BallotCubit>()
                                  .selectCandidate(candidate.candidateId),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: SizedBox(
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
                        onPressed: alreadyVoted || submitting
                            ? null
                            : () async {
                                final selected = selectedId;
                                if (selected == null || selected.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Select a candidate before submitting.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                final verified = await Navigator.of(context)
                                    .push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const FaceVerificationPage(),
                                      ),
                                    );
                                if (verified == true && context.mounted) {
                                  context.read<BallotCubit>().submitVote();
                                }
                              },
                        child: submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                alreadyVoted
                                    ? 'Already voted'
                                    : 'Continue to verification',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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
}
