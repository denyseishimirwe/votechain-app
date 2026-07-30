import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/presentation/auth/view/register_page.dart';

void main() {
  testWidgets('Register form shows validation error on empty submit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('register_submit_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('register_submit_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Full name cannot be empty'), findsOneWidget);
    expect(
      find.byKey(const Key('register_validation_snackbar')),
      findsOneWidget,
    );
  });
}
