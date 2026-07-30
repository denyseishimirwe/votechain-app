import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/services/receipt_hash_service.dart';
import '../models/vote_model.dart';

/// Persists votes to the top-level `Votes` collection.
class VoteRepository {
  VoteRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ReceiptHashService? receiptHashService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _receiptHashService = receiptHashService ?? const ReceiptHashService();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ReceiptHashService _receiptHashService;

  CollectionReference<Map<String, dynamic>> get _votes =>
      _firestore.collection('Votes');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('Users');

  /// Returns true if [electionId] is already in the voter's `votedElections`.
  ///
  /// Voters cannot list the `Votes` collection (security rules), so duplicate
  /// detection is tracked on `Users/{uid}` instead.
  Future<bool> hasAlreadyVoted({
    required String electionId,
    String? voterId,
  }) async {
    final uid = voterId ?? _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('You must be signed in to vote.');
    }

    final userDoc = await _users.doc(uid).get();
    final data = userDoc.data();
    if (data == null) return false;

    final voted = data['votedElections'];
    if (voted is List) {
      return voted.contains(electionId);
    }
    return false;
  }

  /// Creates a `Votes` document with [candidateId] set to the Candidates doc ID.
  Future<VoteModel> submitVote({
    required String electionId,
    required String candidateId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to vote.');
    }

    final alreadyVoted = await hasAlreadyVoted(
      electionId: electionId,
      voterId: user.uid,
    );
    if (alreadyVoted) {
      throw StateError('You have already voted in this election.');
    }

    final now = DateTime.now();
    final receiptHash = _receiptHashService.generate(
      electionId: electionId,
      candidateId: candidateId,
      voterId: user.uid,
      timestamp: now,
    );

    final vote = VoteModel(
      voteId: '',
      electionId: electionId,
      candidateId: candidateId,
      voterId: user.uid,
      encryptedBallot: receiptHash,
      receiptHash: receiptHash,
      timestamp: now,
    );

    final docRef = await _votes.add(vote.toMap());

    await _users.doc(user.uid).set({
      'votedElections': FieldValue.arrayUnion([electionId]),
    }, SetOptions(merge: true));

    return VoteModel(
      voteId: docRef.id,
      electionId: vote.electionId,
      candidateId: vote.candidateId,
      voterId: vote.voterId,
      encryptedBallot: vote.encryptedBallot,
      receiptHash: vote.receiptHash,
      timestamp: vote.timestamp,
    );
  }
}
