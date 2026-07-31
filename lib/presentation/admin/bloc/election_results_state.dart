import 'package:equatable/equatable.dart';
import '../../../data/models/candidate_model.dart';

abstract class ElectionResultsState extends Equatable {
  const ElectionResultsState();

  @override
  List<Object?> get props => [];
}

class ElectionResultsLoading extends ElectionResultsState {
  const ElectionResultsLoading();
}

class ElectionResultsLoaded extends ElectionResultsState {
  final List<CandidateResult> results;
  final int totalVotes;
  final String electionStatus;
  final int? totalEligibleVoters;

  const ElectionResultsLoaded({
    required this.results,
    required this.totalVotes,
    required this.electionStatus,
    this.totalEligibleVoters,
  });

  double? get participationPercent {
    if (totalEligibleVoters == null || totalEligibleVoters! <= 0) return null;
    return (totalVotes / totalEligibleVoters!) * 100;
  }

  @override
  List<Object?> get props => [
    results,
    totalVotes,
    electionStatus,
    totalEligibleVoters,
  ];
}

class ElectionResultsError extends ElectionResultsState {
  final String message;

  const ElectionResultsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ElectionClosing extends ElectionResultsState {
  const ElectionClosing();
}

/// A candidate paired with its vote count, computed by the tally function.
class CandidateResult extends Equatable {
  final CandidateModel candidate;
  final int voteCount;

  const CandidateResult({required this.candidate, required this.voteCount});

  double percentage(int totalVotes) =>
      totalVotes == 0 ? 0.0 : voteCount / totalVotes;

  @override
  List<Object?> get props => [candidate, voteCount];
}
