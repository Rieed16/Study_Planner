import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:study_planner/pages/register_page.dart';
import 'package:study_planner/state/account_state.dart';
import 'package:study_planner/theme/app_theme.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('RegisterPage memvalidasi kecocokan konfirmasi kata sandi',
      (tester) async {
    final fakeAuth = FakeAuthService();
    final accountState = AccountState(
      authService: fakeAuth,
      profileService: FakeProfileService(),
      messagingService: FakeMessagingService(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AccountState>.value(
        value: accountState,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const RegisterPage(),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('register_name_field')),
      'Siti Aminah',
    );
    await tester.enterText(
      find.byKey(const Key('register_email_field')),
      'siti@kampus.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('register_password_field')),
      'rahasia123',
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm_password_field')),
      'berbeda123',
    );

    await tester.tap(find.byKey(const Key('register_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi kata sandi tidak cocok'), findsOneWidget);
    expect(fakeAuth.registerCount, 0);
  });
}
