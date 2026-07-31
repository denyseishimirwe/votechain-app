import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/candidate_model.dart';
import '../../../data/models/vote_model.dart';
import 'election_results_state.dart';

class ElectionResultsCubit extends Cubit<ElectionResultsState> {
  final String electionId;

  ElectionResultsCubit({required this.electionId})
    : super(const ElectionResultsLoading()) {
    loadResults();
  }

  Future<void> loadResults() async {
    emit(const ElectionResultsLoading());
    try {
      // Fetch candidates from the subcollection
      final candidatesSnap = await FirebaseFirestore.instance
          .collection('Elections')
          .doc(electionId)
          .collection('Candidates')
          .get();

      final candidates = candidatesSnap.docs
          .map((d) => CandidateModel.fromMap(d.id, d.data()))
          .toList();

      // Fetch all votes for this election
      final votesSnap = await FirebaseFirestore.instance
          .collection('Votes')
          .where('electionId', isEqualTo: electionId)
          .get();

      final votes = votesSnap.docs
          .map((d) => VoteModel.fromMap(d.id, d.data()))
          .toList();

      // Fetch current election status
      final electionDoc = await FirebaseFirestore.instance
          .collection('Elections')
          .doc(electionId)
          .get();
      final status = electionDoc.data()?['status'] ?? 'live';

      int? totalEligible;
      try {
        final usersSnap = await FirebaseFirestore.instance
            .collection('Users')
            .get();
        totalEligible = usersSnap.docs.length;
      } catch (_) {
        totalEligible = null;
      }

      final tally = tallyVotes(votes, candidates);

      emit(
        ElectionResultsLoaded(
          results: tally,
          totalVotes: votes.length,
          electionStatus: status,
          totalEligibleVoters: totalEligible,
        ),
      );
    } catch (e) {
      emit(ElectionResultsError(e.toString()));
    }
  }

  /// Pure tally function — counts votes per candidate.
  /// Kept as a named method so it is easy to unit-test in isolation.
  static List<CandidateResult> tallyVotes(
    List<VoteModel> votes,
    List<CandidateModel> candidates,
  ) {
    final counts = <String, int>{for (final c in candidates) c.candidateId: 0};

    for (final vote in votes) {
      if (counts.containsKey(vote.candidateId)) {
        counts[vote.candidateId] = counts[vote.candidateId]! + 1;
      }
    }

    return candidates
        .map(
          (c) => CandidateResult(
            candidate: c,
            voteCount: counts[c.candidateId] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) => b.voteCount.compareTo(a.voteCount));
  }

  Future<void> closeElection() async {
    final currentState = state;
    if (currentState is! ElectionResultsLoaded) return;

    emit(const ElectionClosing());
    try {
      await FirebaseFirestore.instance
          .collection('Elections')
          .doc(electionId)
          .update({'status': 'closed'});

      // Reload so the UI reflects the new status
      await loadResults();
    } catch (e) {
      emit(ElectionResultsError(e.toString()));
    }
  }
}
