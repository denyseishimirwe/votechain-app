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

  const DashboardLoaded({required this.elections});

  @override
  List<Object?> get props => [elections];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
