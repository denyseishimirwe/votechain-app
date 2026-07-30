import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/data/models/candidate_model.dart';
import 'package:votechain/data/models/election_model.dart';
import 'package:votechain/data/models/vote_model.dart';
import 'package:votechain/data/repositories/election_repository.dart';
import 'package:votechain/data/repositories/vote_repository.dart';
import 'package:votechain/presentation/voter/bloc/ballot_cubit.dart';
import 'package:votechain/presentation/voter/bloc/ballot_state.dart';

class _FakeElectionRepository implements ElectionRepository {
  _FakeElectionRepository({this.election, this.candidates = const []});

  final ElectionModel? election;
  final List<CandidateModel> candidates;

  @override
  Future<List<CandidateModel>> fetchCandidates(String electionId) async =>
      candidates;

  @override
  Future<ElectionModel?> fetchElection(String electionId) async => election;

  @override
  Future<List<ElectionModel>> fetchLiveElections() async =>
      election == null ? [] : [election!];
}

class _FakeVoteRepository implements VoteRepository {
  _FakeVoteRepository({this.submitResult});

  final VoteModel? submitResult;
  String? lastSubmittedCandidateId;

  @override
  Future<bool> hasAlreadyVoted({
    required String electionId,
    String? voterId,
  }) async =>
      false;

  @override
  Future<VoteModel> submitVote({
    required String electionId,
    required String candidateId,
  }) async {
    lastSubmittedCandidateId = candidateId;
    return submitResult!;
  }
}

ElectionModel _liveElection() {
  return ElectionModel(
    electionId: 'election-1',
    title: 'SU Elections',
    description: 'Student union vote',
    startDate: DateTime(2026, 7, 1),
    endDate: DateTime(2026, 8, 1),
    status: 'live',
    ballotType: 'single',
    publicKeyRSA: '',
    createdByAdminId: 'admin-1',
  );
}

List<CandidateModel> _candidates() {
  return [
    CandidateModel(
      candidateId: 'cand-alice',
      electionId: 'election-1',
      name: 'Alice',
      photoUrl: '',
      manifesto: 'Transparency',
    ),
    CandidateModel(
      candidateId: 'cand-bob',
      electionId: 'election-1',
      name: 'Bob',
      photoUrl: '',
      manifesto: 'Innovation',
    ),
  ];
}

void main() {
  group('BallotCubit', () {
    late _FakeVoteRepository voteRepository;

    blocTest<BallotCubit, BallotState>(
      'loads ballot and selects candidate by Firestore candidateId',
      build: () {
        voteRepository = _FakeVoteRepository();
        return BallotCubit(
          electionId: 'election-1',
          electionRepository: _FakeElectionRepository(
            election: _liveElection(),
            candidates: _candidates(),
          ),
          voteRepository: voteRepository,
        );
      },
      act: (cubit) async {
        await cubit.loadBallot();
        cubit.selectCandidate('cand-alice');
      },
      expect: () => [
        isA<BallotLoading>(),
        isA<BallotReady>()
            .having((s) => s.candidates.length, 'candidates', 2)
            .having((s) => s.selectedCandidateId, 'selected', isNull),
        isA<BallotReady>().having(
          (s) => s.selectedCandidateId,
          'selected',
          'cand-alice',
        ),
      ],
    );

    blocTest<BallotCubit, BallotState>(
      'submitVote writes the selected candidateId',
      build: () {
        voteRepository = _FakeVoteRepository(
          submitResult: VoteModel(
            voteId: 'vote-1',
            electionId: 'election-1',
            candidateId: 'cand-bob',
            voterId: 'voter-1',
            encryptedBallot: 'hash',
            receiptHash: 'hash',
            timestamp: DateTime(2026, 7, 29),
          ),
        );
        return BallotCubit(
          electionId: 'election-1',
          electionRepository: _FakeElectionRepository(
            election: _liveElection(),
            candidates: _candidates(),
          ),
          voteRepository: voteRepository,
        );
      },
      act: (cubit) async {
        await cubit.loadBallot();
        cubit.selectCandidate('cand-bob');
        await cubit.submitVote();
      },
      verify: (_) {
        expect(voteRepository.lastSubmittedCandidateId, 'cand-bob');
      },
      expect: () => [
        isA<BallotLoading>(),
        isA<BallotReady>(),
        isA<BallotReady>().having(
          (s) => s.selectedCandidateId,
          'selected',
          'cand-bob',
        ),
        isA<BallotSubmitting>(),
        isA<BallotSuccess>().having(
          (s) => s.vote.candidateId,
          'candidateId',
          'cand-bob',
        ),
      ],
    );
  });
}
