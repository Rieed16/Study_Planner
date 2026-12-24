import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:study_planner/pages/login_page.dart';
import 'package:study_planner/state/account_state.dart';
import 'package:study_planner/theme/app_theme.dart';

import '../helpers/fakes.dart';

void main() {
  Widget buildLoginTestApp(AccountState accountState) {
    return ChangeNotifierProvider<AccountState>.value(
      value: accountState,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginPage(),
      ),
    );
  }

  testWidgets('LoginPage menampilkan validasi ketika form kosong',
      (tester) async {
    final accountState = AccountState(
      authService: FakeAuthService(),
      profileService: FakeProfileService(),
      messagingService: FakeMessagingService(),
    );

    await tester.pumpWidget(buildLoginTestApp(accountState));
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('LoginPage memanggil signIn ketika email dan password valid',
      (tester) async {
    final fakeAuth = FakeAuthService();
    final accountState = AccountState(
      authService: fakeAuth,
      profileService: FakeProfileService(),
      messagingService: FakeMessagingService(),
    );

    await tester.pumpWidget(buildLoginTestApp(accountState));
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'budi@kampus.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'rahasia123',
    );

    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(fakeAuth.signInCount, 1);
    expect(accountState.isLoggedIn, true);
  });

  testWidgets('LoginPage menampilkan peringatan dan jumlah gagal saat sandi salah',
      (tester) async {
    final fakeAuth = FakeAuthService()..failWithCode = 'wrong-password';
    final accountState = AccountState(
      authService: fakeAuth,
      profileService: FakeProfileService(),
      messagingService: FakeMessagingService(),
    );

    await tester.pumpWidget(buildLoginTestApp(accountState));
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'budi@kampus.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'salah123',
    );

    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_error_banner')), findsOneWidget);
    expect(find.text('Email atau kata sandi salah.'), findsWidgets);
    expect(find.text('Percobaan gagal: 1'), findsOneWidget);
  });
}
