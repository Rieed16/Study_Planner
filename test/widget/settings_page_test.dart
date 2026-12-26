import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:study_planner/pages/settings_page.dart';
import 'package:study_planner/state/account_state.dart';
import 'package:study_planner/state/study_state.dart';
import 'package:study_planner/state/theme_state.dart';
import 'package:study_planner/theme/app_theme.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets(
      'SettingsPage menampilkan akun, toggle dark mode, dan tombol keluar',
      (tester) async {
    final fakeAuth = FakeAuthService();
    final accountState = AccountState(
      authService: fakeAuth,
      profileService: FakeProfileService(),
      messagingService: FakeMessagingService(),
    );
    await accountState.signIn(
      email: 'budi@kampus.ac.id',
      password: 'password123',
    );

    final themeState = ThemeState(
      storage: FakeSettingsStorage(),
      initialDarkMode: false,
      initialLastCourse: 'Pemrograman Mobile',
    );
    final studyState = StudyState(repository: FakeStudyRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AccountState>.value(value: accountState),
          ChangeNotifierProvider<ThemeState>.value(value: themeState),
          ChangeNotifierProvider<StudyState>.value(value: studyState),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsPage(),
        ),
      ),
    );

    expect(find.text('budi@kampus.ac.id'), findsOneWidget);
    expect(themeState.themePreset, AppThemePreset.pastel);

    await tester.tap(find.byKey(const Key('theme_preset_forest')));
    await tester.pumpAndSettle();
    expect(themeState.themePreset, AppThemePreset.forest);

    await tester.scrollUntilVisible(
      find.text('Pemrograman Mobile'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pemrograman Mobile'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(themeState.isDarkMode, true);

    await tester.scrollUntilVisible(
      find.byKey(const Key('logout_button')),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();
    expect(fakeAuth.signOutCount, 1);
    expect(accountState.isLoggedIn, false);
  });
}
