import 'package:equatable/equatable.dart';
import '../../../data/models/election_model.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final List<ElectionModel> elections;
  final int votesCast;
  final int activeElections;
  final int? totalVoters;

  const DashboardLoaded({
    required this.elections,
    required this.votesCast,
    required this.activeElections,
    this.totalVoters,
  });

  double? get turnoutPercent {
    if (totalVoters == null || totalVoters! <= 0) return null;
    return (votesCast / totalVoters!) * 100;
  }

  @override
  List<Object?> get props => [
    elections,
    votesCast,
    activeElections,
    totalVoters,
  ];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
