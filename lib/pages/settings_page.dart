import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/flashcard_state.dart';
import '../state/pomodoro_state.dart';
import '../state/study_state.dart';
import '../state/theme_state.dart';
import '../theme/app_colors.dart';

/// Halaman Pengaturan: Toggle Dark Mode, info mata kuliah terakhir, & reset cache lokal.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text(
                'Mode Gelap (Dark Theme)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Preferensi tema disimpan otomatis menggunakan SharedPreferencesAsync',
              ),
              secondary: Icon(
                themeState.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
              ),
              value: themeState.isDarkMode,
              onChanged: (value) =>
                  context.read<ThemeState>().toggleDarkMode(value),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bookmark_rounded),
              title: const Text(
                'Mata Kuliah Terakhir Dibuka',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                themeState.lastCourse,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.pastelPink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Tersimpan',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_done_outlined),
              title: const Text(
                'Integrasi Firebase (Minggu 2)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Struktur repository & model siap untuk Firebase Auth, Firestore, dan FCM.',
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.pastelCoral,
              foregroundColor: AppColors.textDark,
            ),
            onPressed: () => _confirmResetCache(context),
            icon: const Icon(Icons.delete_sweep_rounded),
            label: const Text('Reset Cache Lokal'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmResetCache(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Cache Lokal?'),
          content: const Text(
            'Data tugas lokal akan dihapus, catatan, jadwal & flashcard dikembalikan ke data awal, dan preferensi direset.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<ThemeState>().resetPreferences();
    if (!context.mounted) return;
    await context.read<StudyState>().resetLocalCache();
    if (!context.mounted) return;
    await context.read<FlashcardState>().load();
    if (!context.mounted) return;
    await context.read<PomodoroState>().clearAll();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache lokal dan preferensi berhasil direset.'),
        ),
      );
    }
  }
}
