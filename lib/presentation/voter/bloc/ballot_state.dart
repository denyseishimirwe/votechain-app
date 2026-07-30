import 'package:equatable/equatable.dart';

import '../../../data/models/candidate_model.dart';
import '../../../data/models/election_model.dart';
import '../../../data/models/vote_model.dart';

sealed class BallotState extends Equatable {
  const BallotState();

  @override
  List<Object?> get props => [];
}

class BallotLoading extends BallotState {
  const BallotLoading();
}

class BallotReady extends BallotState {
  const BallotReady({
    required this.election,
    required this.candidates,
    this.selectedCandidateId,
    this.alreadyVoted = false,
  });

  final ElectionModel election;
  final List<CandidateModel> candidates;
  final String? selectedCandidateId;
  final bool alreadyVoted;

  BallotReady copyWith({
    ElectionModel? election,
    List<CandidateModel>? candidates,
    String? selectedCandidateId,
    bool? alreadyVoted,
    bool clearSelection = false,
  }) {
    return BallotReady(
      election: election ?? this.election,
      candidates: candidates ?? this.candidates,
      selectedCandidateId: clearSelection
          ? null
          : (selectedCandidateId ?? this.selectedCandidateId),
      alreadyVoted: alreadyVoted ?? this.alreadyVoted,
    );
  }

  @override
  List<Object?> get props => [
    election,
    candidates,
    selectedCandidateId,
    alreadyVoted,
  ];
}

class BallotSubmitting extends BallotState {
  const BallotSubmitting({
    required this.election,
    required this.candidates,
    required this.selectedCandidateId,
  });

  final ElectionModel election;
  final List<CandidateModel> candidates;
  final String selectedCandidateId;

  @override
  List<Object?> get props => [election, candidates, selectedCandidateId];
}

class BallotSuccess extends BallotState {
  const BallotSuccess(this.vote);

  final VoteModel vote;

  @override
  List<Object?> get props => [vote];
}

class BallotError extends BallotState {
  const BallotError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
