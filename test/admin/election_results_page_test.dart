import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/presentation/admin/bloc/election_results_cubit.dart';
import 'package:votechain/presentation/admin/bloc/election_results_state.dart';
import 'package:votechain/presentation/admin/view/election_results_page.dart';

/// A minimal fake cubit that immediately emits the state we pass to it,
/// without making any Firestore calls — so no Firebase initialisation needed.
///
/// Overrides [loadResults] as a no-op so the super constructor does not reach
/// Firestore. The desired test state is emitted after construction.
class _FakeResultsCubit extends ElectionResultsCubit {
  final ElectionResultsState fakeInitialState;

  _FakeResultsCubit(this.fakeInitialState) : super(electionId: 'test');

  @override
  Future<void> loadResults() async {
    // no-op — prevents Firestore access during tests
    emit(fakeInitialState);
  }
}

Widget _wrap(ElectionResultsState state) {
  return MaterialApp(
    home: BlocProvider<ElectionResultsCubit>(
      create: (_) => _FakeResultsCubit(state),
      child: const ElectionResultsView(electionTitle: 'Test Election'),
    ),
  );
}

void main() {
  group('ElectionResultsPage widget tests', () {
    testWidgets('shows "No votes yet" empty state when totalVotes is 0', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ElectionResultsLoaded(
            results: [],
            totalVotes: 0,
            electionStatus: 'live',
          ),
        ),
      );

      await tester.pump();

      expect(find.byKey(const Key('empty_votes_state')), findsOneWidget);
      expect(find.text('No votes yet'), findsOneWidget);
    });

    testWidgets('shows CircularProgressIndicator when loading', (tester) async {
      await tester.pumpWidget(_wrap(const ElectionResultsLoading()));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows Close Election button when election is live', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ElectionResultsLoaded(
            results: [],
            totalVotes: 0,
            electionStatus: 'live',
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Close Election'), findsOneWidget);
    });

    testWidgets('does not show Close Election button when election is closed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ElectionResultsLoaded(
            results: [],
            totalVotes: 0,
            electionStatus: 'closed',
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Close Election'), findsNothing);
    });
  });
}
