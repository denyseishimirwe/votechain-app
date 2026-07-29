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
      final snap = await FirebaseFirestore.instance
          .collection('Elections')
          .orderBy('startDate', descending: true)
          .get();

      final elections = snap.docs
          .map((d) => ElectionModel.fromMap(d.id, d.data()))
          .toList();

      emit(DashboardLoaded(elections: elections));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
