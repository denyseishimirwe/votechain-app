import 'package:equatable/equatable.dart';

import '../../../data/models/election_model.dart';

sealed class VoterHomeState extends Equatable {
  const VoterHomeState();

  @override
  List<Object?> get props => [];
}

class VoterHomeLoading extends VoterHomeState {
  const VoterHomeLoading();
}

class VoterHomeLoaded extends VoterHomeState {
  const VoterHomeLoaded({
    required this.elections,
    required this.votedElectionIds,
  });

  final List<ElectionModel> elections;
  final Set<String> votedElectionIds;

  @override
  List<Object?> get props => [elections, votedElectionIds];
}

class VoterHomeError extends VoterHomeState {
  const VoterHomeError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
