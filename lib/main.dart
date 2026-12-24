import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'pages/main_navigation_page.dart';
import 'state/flashcard_state.dart';
import 'state/pomodoro_state.dart';
import 'state/study_state.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  // Fondasi Firebase (Minggu 2):
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final settingsStorage = SettingsStorage();
  final isDarkMode = await settingsStorage.getIsDarkMode();
  final lastCourse = await settingsStorage.getLastCourse();

  runApp(
    StudyPlannerApp(
      settingsStorage: settingsStorage,
      initialDarkMode: isDarkMode,
      initialLastCourse: lastCourse,
    ),
  );
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({
    super.key,
    required this.settingsStorage,
    required this.initialDarkMode,
    required this.initialLastCourse,
  });

  final SettingsStorage settingsStorage;
  final bool initialDarkMode;
  final String initialLastCourse;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeState>(
          create: (_) => ThemeState(
            storage: settingsStorage,
            initialDarkMode: initialDarkMode,
            initialLastCourse: initialLastCourse,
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
      child: Selector<ThemeState, ThemeMode>(
        selector: (_, themeState) => themeState.themeMode,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'StudyPlanner',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const MainNavigationPage(),
          );
        },
      ),
    );
  }
}