import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/election_repository.dart';
import '../../../data/repositories/vote_repository.dart';
import 'ballot_state.dart';

class BallotCubit extends Cubit<BallotState> {
  BallotCubit({
    required this.electionId,
    ElectionRepository? electionRepository,
    VoteRepository? voteRepository,
  }) : _electionRepository = electionRepository ?? ElectionRepository(),
       _voteRepository = voteRepository ?? VoteRepository(),
       super(const BallotLoading());

  final String electionId;
  final ElectionRepository _electionRepository;
  final VoteRepository _voteRepository;

  Future<void> loadBallot() async {
    emit(const BallotLoading());
    try {
      final election = await _electionRepository.fetchElection(electionId);
      if (election == null) {
        emit(const BallotError('Election not found.'));
        return;
      }

      if (election.status != 'live') {
        emit(
          BallotError(
            'This election is ${election.status} and is not accepting votes.',
          ),
        );
        return;
      }

      final candidates = await _electionRepository.fetchCandidates(electionId);
      final alreadyVoted = await _voteRepository.hasAlreadyVoted(
        electionId: electionId,
      );

      emit(
        BallotReady(
          election: election,
          candidates: candidates,
          alreadyVoted: alreadyVoted,
        ),
      );
    } catch (e) {
      emit(BallotError(e.toString()));
    }
  }

  void selectCandidate(String candidateId) {
    final current = state;
    if (current is! BallotReady || current.alreadyVoted) return;
    emit(current.copyWith(selectedCandidateId: candidateId));
  }

  Future<void> submitVote() async {
    final current = state;
    if (current is! BallotReady) return;

    final candidateId = current.selectedCandidateId;
    if (candidateId == null || candidateId.isEmpty) {
      emit(const BallotError('Select a candidate before submitting.'));
      // Restore ready state so the user can try again.
      emit(current);
      return;
    }

    if (current.alreadyVoted) {
      emit(const BallotError('You have already voted in this election.'));
      emit(current);
      return;
    }

    if (current.election.status != 'live') {
      emit(
        BallotError(
          'This election is ${current.election.status} and is not accepting votes.',
        ),
      );
      return;
    }

    emit(
      BallotSubmitting(
        election: current.election,
        candidates: current.candidates,
        selectedCandidateId: candidateId,
      ),
    );

    try {
      final vote = await _voteRepository.submitVote(
        electionId: electionId,
        candidateId: candidateId,
      );
      emit(BallotSuccess(vote));
    } catch (e) {
      emit(BallotError(e.toString()));
      emit(current);
    }
  }
}
