import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/election_model.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(const DashboardLoading()) {
    loadElections();
  }

  Future<void> loadElections() async {
    emit(const DashboardLoading());
    try {
      final electionsSnap = await FirebaseFirestore.instance
          .collection('Elections')
          .orderBy('startDate', descending: true)
          .get();

      final elections = electionsSnap.docs
          .map((d) => ElectionModel.fromMap(d.id, d.data()))
          .toList();

      var votesCast = 0;
      try {
        final votesSnap = await FirebaseFirestore.instance
            .collection('Votes')
            .get();
        votesCast = votesSnap.docs.length;
      } catch (_) {
        votesCast = 0;
      }

      int? totalVoters;
      try {
        final usersSnap = await FirebaseFirestore.instance
            .collection('Users')
            .get();
        totalVoters = usersSnap.docs.length;
      } catch (_) {
        totalVoters = null;
      }

      final activeElections = elections
          .where((e) => e.status.toLowerCase() == 'live')
          .length;

      emit(
        DashboardLoaded(
          elections: elections,
          votesCast: votesCast,
          activeElections: activeElections,
          totalVoters: totalVoters,
        ),
      );
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
