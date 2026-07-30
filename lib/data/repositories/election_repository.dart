import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/candidate_model.dart';
import '../models/election_model.dart';

/// Reads elections and their Candidates subcollections for the voter ballot.
class ElectionRepository {
  ElectionRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _elections =>
      _firestore.collection('Elections');

  /// Live elections only — closed/draft ballots are not offered to voters.
  Future<List<ElectionModel>> fetchLiveElections() async {
    final snap = await _elections.where('status', isEqualTo: 'live').get();
    return snap.docs
        .map((doc) => ElectionModel.fromMap(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));
  }

  Future<ElectionModel?> fetchElection(String electionId) async {
    final doc = await _elections.doc(electionId).get();
    if (!doc.exists || doc.data() == null) return null;
    return ElectionModel.fromMap(doc.id, doc.data()!);
  }

  Future<List<CandidateModel>> fetchCandidates(String electionId) async {
    final snap = await _elections
        .doc(electionId)
        .collection('Candidates')
        .get();
    return snap.docs
        .map((doc) => CandidateModel.fromMap(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
