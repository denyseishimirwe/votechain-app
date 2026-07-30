import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/data/models/candidate_model.dart';
import 'package:votechain/data/models/vote_model.dart';
import 'package:votechain/presentation/admin/bloc/election_results_cubit.dart';
import 'package:votechain/presentation/admin/bloc/election_results_state.dart';

void main() {
  group('ElectionResultsCubit.tallyVotes', () {
    final candidateA = CandidateModel(
      candidateId: 'cand-a',
      electionId: 'election-1',
      name: 'Alice',
      photoUrl: '',
      manifesto: '',
    );
    final candidateB = CandidateModel(
      candidateId: 'cand-b',
      electionId: 'election-1',
      name: 'Bob',
      photoUrl: '',
      manifesto: '',
    );

    VoteModel makeVote(String candidateId) => VoteModel(
      voteId: 'v-${candidateId}_${DateTime.now().microsecondsSinceEpoch}',
      electionId: 'election-1',
      candidateId: candidateId,
      voterId: 'voter-1',
      encryptedBallot: 'hash',
      receiptHash: 'receipt',
      timestamp: DateTime.now(),
    );

    test('returns zero counts for all candidates when there are no votes', () {
      final results = ElectionResultsCubit.tallyVotes([], [
        candidateA,
        candidateB,
      ]);

      expect(results.length, 2);
      expect(results.every((r) => r.voteCount == 0), isTrue);
    });

    test('counts votes correctly per candidate', () {
      final votes = [
        makeVote('cand-a'),
        makeVote('cand-a'),
        makeVote('cand-b'),
      ];

      final results = ElectionResultsCubit.tallyVotes(votes, [
        candidateA,
        candidateB,
      ]);

      final alice = results.firstWhere(
        (r) => r.candidate.candidateId == 'cand-a',
      );
      final bob = results.firstWhere(
        (r) => r.candidate.candidateId == 'cand-b',
      );

      expect(alice.voteCount, 2);
      expect(bob.voteCount, 1);
    });

    test('results are sorted descending by vote count', () {
      final votes = [
        makeVote('cand-b'),
        makeVote('cand-b'),
        makeVote('cand-a'),
      ];

      final results = ElectionResultsCubit.tallyVotes(votes, [
        candidateA,
        candidateB,
      ]);

      expect(results.first.candidate.candidateId, 'cand-b');
      expect(results.last.candidate.candidateId, 'cand-a');
    });

    test('ignores votes with unknown candidateId', () {
      final votes = [makeVote('cand-a'), makeVote('unknown-id')];

      final results = ElectionResultsCubit.tallyVotes(votes, [
        candidateA,
        candidateB,
      ]);

      final alice = results.firstWhere(
        (r) => r.candidate.candidateId == 'cand-a',
      );
      final bob = results.firstWhere(
        (r) => r.candidate.candidateId == 'cand-b',
      );

      expect(alice.voteCount, 1);
      expect(bob.voteCount, 0);
    });

    test('percentage returns 0 when totalVotes is 0', () {
      final result = CandidateResult(candidate: candidateA, voteCount: 0);
      expect(result.percentage(0), 0.0);
    });

    test('percentage is correct when totalVotes > 0', () {
      final result = CandidateResult(candidate: candidateA, voteCount: 3);
      expect(result.percentage(4), closeTo(0.75, 0.0001));
    });
  });
}
