abstract class CreateElectionState {}

class CreateElectionInitial extends CreateElectionState {}

class CreateElectionSubmitting extends CreateElectionState {}

class CreateElectionSuccess extends CreateElectionState {}

class CreateElectionFailure extends CreateElectionState {
  final String message;
  CreateElectionFailure(this.message);
}
