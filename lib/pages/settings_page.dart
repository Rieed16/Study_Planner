import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../state/flashcard_state.dart';
import '../state/pomodoro_state.dart';
import '../state/study_state.dart';
import '../state/theme_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Halaman Pengaturan: akun, galeri tema visual, mode gelap, mata kuliah terakhir,
/// dan reset cache lokal.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    final themeState = context.watch<ThemeState>();
    final accountState = context.watch<AccountState>();
    final name = accountState.displayName ?? 'Pengguna';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // ==================== AKUN ====================
          _SectionLabel(label: 'Akun', icon: Icons.person_outline_rounded),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.primary,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          accountState.email ?? 'Belum masuk',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('logout_button'),
                    onPressed: accountState.isLoading
                        ? null
                        : () => context.read<AccountState>().signOut(),
                    style: TextButton.styleFrom(
                      foregroundColor: (theme.brightness == Brightness.dark
      ? const Color(0xFFF87171)
      : palette.danger),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Keluar',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ==================== TAMPILAN ====================
          _SectionLabel(
            label: 'Tema Tampilan',
            icon: Icons.palette_outlined,
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Pilih suasana warna yang paling nyaman untuk belajar.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            itemCount: AppThemePreset.values.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              // Tinggi tetap agar kartu tidak pernah overflow di layar sempit.
              mainAxisExtent: 106,
            ),
            itemBuilder: (context, index) {
              final preset = AppThemePreset.values[index];
              return _ThemePreviewCard(
                preset: preset,
                isDark: themeState.isDarkMode,
                isSelected: themeState.themePreset == preset,
                onTap: () => context.read<ThemeState>().setThemePreset(preset),
              );
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              secondary: Icon(
                themeState.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text(
                'Mode Gelap',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              subtitle: Text(
                themeState.isDarkMode
                    ? 'Aktif — nyaman untuk belajar malam'
                    : 'Nonaktif — tampilan terang lembut',
                style: theme.textTheme.bodySmall,
              ),
              value: themeState.isDarkMode,
              onChanged: (value) =>
                  context.read<ThemeState>().toggleDarkMode(value),
            ),
          ),
          const SizedBox(height: 20),

          // ==================== PREFERENSI ====================
          _SectionLabel(
            label: 'Preferensi',
            icon: Icons.tune_rounded,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Icon(
                Icons.bookmark_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text(
                'Mata Kuliah Terakhir',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              subtitle: Text(
                themeState.lastCourse,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.chipSelected,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Tersimpan',
                  style: TextStyle(
                    color: palette.cardText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ==================== DATA LOKAL ====================
          _SectionLabel(
            label: 'Data Lokal',
            icon: Icons.storage_outlined,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Icon(
                Icons.delete_sweep_rounded,
                color: (theme.brightness == Brightness.dark
      ? const Color(0xFFF87171)
      : palette.danger),
              ),
              title: Text(
                'Reset Cache Lokal',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: (theme.brightness == Brightness.dark
      ? const Color(0xFFF87171)
      : palette.danger),
                ),
              ),
              subtitle: Text(
                'Hapus data tugas lokal dan kembalikan preferensi awal',
                style: theme.textTheme.bodySmall,
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: theme.textTheme.bodySmall?.color,
              ),
              onTap: () => _confirmResetCache(context),
            ),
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(fontSize: 14.5),
          ),
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.preset,
    required this.isDark,
    required this.isSelected,
    required this.onTap,
  });

  final AppThemePreset preset;
  final bool isDark;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewTheme = isDark
        ? AppTheme.getDarkTheme(preset)
        : AppTheme.getLightTheme(preset);
    final previewPalette = previewTheme.extension<StudyPalette>()!;

    return InkWell(
      key: Key('theme_preset_${preset.storageKey}'),
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: previewTheme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : previewPalette.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Tinggi baris atas dijaga tetap 18px agar kartu aktif & tidak aktif sejajar.
            SizedBox(
              height: 18,
              child: Row(
                children: [
                  _SwatchDot(color: previewTheme.colorScheme.primary),
                  const SizedBox(width: 4),
                  _SwatchDot(color: previewPalette.scheduleCard),
                  const SizedBox(width: 4),
                  _SwatchDot(color: previewPalette.noteCard),
                  const SizedBox(width: 4),
                  _SwatchDot(color: previewPalette.urgentCard),
                  const Spacer(),
                  if (isSelected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
            ),
            Container(
              height: 11,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: previewPalette.heroGradient,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  preset.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: previewPalette.cardText,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  preset.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: previewPalette.cardMutedText,
                    fontSize: 11,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchDot extends StatelessWidget {
  const _SwatchDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.08),
          width: 0.5,
        ),
      ),
    );
  }
}
