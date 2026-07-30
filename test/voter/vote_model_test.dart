import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/data/models/vote_model.dart';

void main() {
  test('VoteModel.toMap includes candidateId and voterId for Firestore', () {
    final vote = VoteModel(
      voteId: 'vote-1',
      electionId: 'election-1',
      candidateId: 'cand-alice-doc-id',
      voterId: 'uid-123',
      encryptedBallot: 'abc',
      receiptHash: 'abc',
      timestamp: DateTime.utc(2026, 7, 29, 10, 0, 0),
    );

    final map = vote.toMap();

    expect(map['candidateId'], 'cand-alice-doc-id');
    expect(map['voterId'], 'uid-123');
    expect(map['electionId'], 'election-1');
    expect(map['receiptHash'], 'abc');
    expect(map['encryptedBallot'], 'abc');
    expect(map['timestamp'], '2026-07-29T10:00:00.000Z');
    expect(map.containsKey('voteId'), isFalse);
  });

  test('VoteModel.fromMap reads candidateId from Firestore document', () {
    final vote = VoteModel.fromMap('vote-9', {
      'electionId': 'election-1',
      'candidateId': 'cand-bob-doc-id',
      'voterId': 'uid-9',
      'encryptedBallot': 'hash',
      'receiptHash': 'hash',
      'timestamp': '2026-07-29T10:00:00.000Z',
    });

    expect(vote.voteId, 'vote-9');
    expect(vote.candidateId, 'cand-bob-doc-id');
    expect(vote.voterId, 'uid-9');
  });
}
