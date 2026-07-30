import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/data/models/candidate_model.dart';
import 'package:votechain/data/models/election_model.dart';
import 'package:votechain/presentation/voter/bloc/ballot_cubit.dart';
import 'package:votechain/presentation/voter/bloc/ballot_state.dart';
import 'package:votechain/presentation/voter/view/ballot_page.dart';

class _StubBallotCubit extends Cubit<BallotState> implements BallotCubit {
  _StubBallotCubit(super.initialState);

  @override
  String get electionId => 'election-1';

  @override
  Future<void> loadBallot() async {}

  @override
  void selectCandidate(String candidateId) {}

  @override
  Future<void> submitVote() async {}
}

void main() {
  testWidgets('BallotView shows candidates and submit button', (tester) async {
    final election = ElectionModel(
      electionId: 'election-1',
      title: 'SU Elections',
      description: 'Choose your representative',
      startDate: DateTime(2026, 7, 1),
      endDate: DateTime(2026, 8, 1),
      status: 'live',
      ballotType: 'single',
      publicKeyRSA: '',
      createdByAdminId: 'admin-1',
    );

    final cubit = _StubBallotCubit(
      BallotReady(
        election: election,
        candidates: [
          CandidateModel(
            candidateId: 'cand-alice',
            electionId: 'election-1',
            name: 'Alice',
            photoUrl: '',
            manifesto: '',
          ),
          CandidateModel(
            candidateId: 'cand-bob',
            electionId: 'election-1',
            name: 'Bob',
            photoUrl: '',
            manifesto: '',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<BallotCubit>.value(
          value: cubit,
          child: const BallotView(electionTitle: 'SU Elections'),
        ),
      ),
    );

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Continue to verification'), findsOneWidget);

    await cubit.close();
  });
}
