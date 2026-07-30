import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/election_repository.dart';
import 'voter_home_state.dart';

class VoterHomeCubit extends Cubit<VoterHomeState> {
  VoterHomeCubit({
    ElectionRepository? electionRepository,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _electionRepository = electionRepository ?? ElectionRepository(),
       _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       super(const VoterHomeLoading());

  final ElectionRepository _electionRepository;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Future<void> loadElections() async {
    emit(const VoterHomeLoading());
    try {
      final elections = await _electionRepository.fetchLiveElections();
      final votedIds = await _fetchVotedElectionIds();
      emit(VoterHomeLoaded(elections: elections, votedElectionIds: votedIds));
    } catch (e) {
      emit(VoterHomeError(e.toString()));
    }
  }

  Future<Set<String>> _fetchVotedElectionIds() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return <String>{};

    final doc = await _firestore.collection('Users').doc(uid).get();
    final voted = doc.data()?['votedElections'];
    if (voted is List) {
      return voted.whereType<String>().toSet();
    }
    return <String>{};
  }
}
