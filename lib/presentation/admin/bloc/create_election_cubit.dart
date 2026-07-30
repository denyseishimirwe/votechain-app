import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_election_state.dart';

class CreateElectionCubit extends Cubit<CreateElectionState> {
  CreateElectionCubit() : super(CreateElectionInitial());

  Future<void> submitElection({
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> candidateNames,
    String ballotType = 'single',
  }) async {
    if (title.trim().isEmpty) {
      emit(CreateElectionFailure('Title cannot be empty'));
      return;
    }

    if (candidateNames.where((n) => n.trim().isNotEmpty).isEmpty) {
      emit(CreateElectionFailure('Add at least one candidate'));
      return;
    }

    emit(CreateElectionSubmitting());

    try {
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? 'test-admin-1';

      final electionRef = await FirebaseFirestore.instance
          .collection('Elections')
          .add({
            'title': title,
            'description': description,
            'startDate': startDate.toIso8601String(),
            'endDate': endDate.toIso8601String(),
            'status': 'live',
            'ballotType': ballotType,
            'createdByAdminId': adminId,
          });

      for (final name in candidateNames) {
        if (name.trim().isEmpty) continue;
        await FirebaseFirestore.instance
            .collection('Elections')
            .doc(electionRef.id)
            .collection('Candidates')
            .add({'name': name, 'photoUrl': '', 'manifesto': ''});
      }

      emit(CreateElectionSuccess());
    } catch (e) {
      emit(CreateElectionFailure(e.toString()));
    }
  }
}
