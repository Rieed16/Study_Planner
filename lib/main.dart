import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'messaging/messaging_service.dart';
import 'state/account_state.dart';
import 'state/flashcard_state.dart';
import 'state/pomodoro_state.dart';
import 'state/study_state.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';
import 'theme/app_theme.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final settingsStorage = SettingsStorage();
  final isDarkMode = await settingsStorage.getIsDarkMode();
  final lastCourse = await settingsStorage.getLastCourse();
  final presetKey = await settingsStorage.getThemePreset();
  final initialPreset = AppThemePreset.fromKey(presetKey);

  final accountState = AccountState();
  await accountState.restoreSession();

  final messagingService = MessagingService();
  await messagingService.initialize(
    scaffoldMessengerKey,
    onTokenRefresh: (_) => accountState.syncFcmToken(),
  );

  runApp(
    StudyPlannerApp(
      settingsStorage: settingsStorage,
      initialDarkMode: isDarkMode,
      initialLastCourse: lastCourse,
      initialPreset: initialPreset,
      accountState: accountState,
    ),
  );
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({
    super.key,
    required this.settingsStorage,
    required this.initialDarkMode,
    required this.initialLastCourse,
    this.initialPreset = AppThemePreset.cozy,
    this.accountState,
  });

  final SettingsStorage settingsStorage;
  final bool initialDarkMode;
  final String initialLastCourse;
  final AppThemePreset initialPreset;
  final AccountState? accountState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AccountState>(
          create: (_) => accountState ?? AccountState(),
        ),
        ChangeNotifierProvider<ThemeState>(
          create: (_) => ThemeState(
            storage: settingsStorage,
            initialDarkMode: initialDarkMode,
            initialLastCourse: initialLastCourse,
            initialPreset: initialPreset,
          ),
        ),
        ChangeNotifierProvider<StudyState>(
          create: (_) => StudyState(initialCourse: initialLastCourse)..initialize(),
        ),
        ChangeNotifierProvider<FlashcardState>(
          create: (_) => FlashcardState()..load(),
        ),
        ChangeNotifierProvider<PomodoroState>(
          create: (_) => PomodoroState()..load(),
        ),
      ],
      child: Selector<ThemeState, ({ThemeMode mode, AppThemePreset preset})>(
        selector: (_, themeState) => (
          mode: themeState.themeMode,
          preset: themeState.themePreset,
        ),
        builder: (context, config, _) {
          return MaterialApp(
            title: 'StudyPlanner',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: scaffoldMessengerKey,
            theme: AppTheme.getLightTheme(config.preset),
            darkTheme: AppTheme.getDarkTheme(config.preset),
            themeMode: config.mode,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}