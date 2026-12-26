import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:study_planner/auth_gate.dart';
import 'package:study_planner/state/account_state.dart';
import 'package:study_planner/state/flashcard_state.dart';
import 'package:study_planner/state/pomodoro_state.dart';
import 'package:study_planner/state/study_state.dart';
import 'package:study_planner/state/theme_state.dart';
import 'package:study_planner/theme/app_theme.dart';

import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('Alur utama: Login -> Dashboard -> Tambah Tugas -> Pengaturan',
      (tester) async {
    final fakeAuth = FakeAuthService();
    final accountState = AccountState(
      authService: fakeAuth,
      profileService: FakeProfileService(),
      messagingService: FakeMessagingService(),
    );
    final themeState = ThemeState(
      storage: FakeSettingsStorage(),
      initialDarkMode: false,
      initialLastCourse: 'Semua',
    );
    final studyState = StudyState(repository: FakeStudyRepository());
    await studyState.initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AccountState>.value(value: accountState),
          ChangeNotifierProvider<ThemeState>.value(value: themeState),
          ChangeNotifierProvider<StudyState>.value(value: studyState),
          ChangeNotifierProvider<FlashcardState>(
            create: (_) => FlashcardState(),
          ),
          ChangeNotifierProvider<PomodoroState>(
            create: (_) => PomodoroState(),
          ),
        ],
        child: Selector<ThemeState, ThemeMode>(
          selector: (_, s) => s.themeMode,
          builder: (_, mode, _) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              home: const AuthGate(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Berada di LoginPage
    expect(find.text('Masuk ke StudyPlanner'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'budi@kampus.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    // 2. Masuk ke MainNavigationPage (Dashboard)
    expect(find.text('Halo, Budi!'), findsOneWidget);

    // 3. Pindah ke tab Tugas (lewat tooltip karena tab tidak aktif hanya menampilkan ikon)
    await tester.tap(find.byTooltip('Tugas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tugas Baru'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task_title_field')),
      'Tugas Integration Test',
    );
    await tester.tap(find.byKey(const Key('task_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Tugas Integration Test'), findsOneWidget);

    // 4. Buka Drawer -> Pengaturan dan aktifkan Dark Mode
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer_settings_tile')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(Switch),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(themeState.isDarkMode, true);
  });
}
