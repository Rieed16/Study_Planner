import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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

  final settingsStorage = SettingsStorage();

  // Jalankan inisialisasi lokal & Firebase secara paralel agar splash tidak tertahan.
  final results = await Future.wait<dynamic>([
    initializeDateFormatting('id_ID'),
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
    settingsStorage.getIsDarkMode(),
    settingsStorage.getLastCourse(),
    settingsStorage.getThemePreset(),
  ]);

  // Daftarkan handler FCM untuk kondisi background & terminated.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final isDarkMode = results[2] as bool;
  final lastCourse = results[3] as String;
  final initialPreset = AppThemePreset.fromKey(results[4] as String);

  final accountState = AccountState();
  final messagingService = MessagingService();

  // Tampilkan UI segera tanpa menunggu jaringan (Firestore / FCM token).
  runApp(
    StudyPlannerApp(
      settingsStorage: settingsStorage,
      initialDarkMode: isDarkMode,
      initialLastCourse: lastCourse,
      initialPreset: initialPreset,
      accountState: accountState,
    ),
  );

  // Sinkronisasi sesi, profil, & FCM berjalan di latar belakang setelah frame pertama.
  unawaited(accountState.restoreSession());
  unawaited(
    messagingService.initialize(
      scaffoldMessengerKey,
      onTokenReady: (token) => accountState.syncFcmToken(token: token),
      onTokenRefresh: (token) => accountState.syncFcmToken(token: token),
    ),
  );
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({
    super.key,
    required this.settingsStorage,
    required this.initialDarkMode,
    required this.initialLastCourse,
    this.initialPreset = AppThemePreset.pastel,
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