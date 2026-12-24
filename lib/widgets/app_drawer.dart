import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/settings_page.dart';
import '../state/account_state.dart';
import '../state/theme_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Drawer utama StudyPlanner untuk navigasi akun, ganti tema cepat, mode gelap,
/// halaman Pengaturan, dan keluar dari akun.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    this.currentIndex,
    this.onSelectTab,
  });

  final int? currentIndex;
  final ValueChanged<int>? onSelectTab;

  static const _tabs = [
    (icon: Icons.dashboard_outlined, label: 'Dashboard'),
    (icon: Icons.description_outlined, label: 'Catatan'),
    (icon: Icons.calendar_today_outlined, label: 'Jadwal'),
    (icon: Icons.check_circle_outline, label: 'Tugas'),
    (icon: Icons.school_outlined, label: 'Belajar'),
  ];

  Future<void> _confirmLogout(BuildContext context) async {
    final account = context.read<AccountState>();
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (shouldLogout == true) {
      await account.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    final account = context.watch<AccountState>();
    final themeState = context.watch<ThemeState>();
    final name = account.displayName ?? 'Mahasiswa';
    final email = account.email ?? 'Belum masuk';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Drawer(
      child: Column(
        children: [
          // Header Profil Bergaya Editorial
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 20,
              20,
              20,
            ),
            decoration: BoxDecoration(
              gradient: palette.heroGradient,
              border: Border(
                bottom: BorderSide(color: palette.cardBorder),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.cardText,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.cardMutedText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (onSelectTab != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'Navigasi',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (var i = 0; i < _tabs.length; i++)
                    ListTile(
                      leading: Icon(
                        _tabs[i].icon,
                        color: currentIndex == i
                            ? palette.cardText
                            : null,
                      ),
                      title: Text(
                        _tabs[i].label,
                        style: TextStyle(
                          fontWeight: currentIndex == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: currentIndex == i
                              ? palette.cardText
                              : null,
                        ),
                      ),
                      selected: currentIndex == i,
                      selectedTileColor: palette.chipSelected,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      onTap: () {
                        Navigator.pop(context);
                        onSelectTab!(i);
                      },
                    ),
                  const Divider(height: 20),
                ],

                // Quick Theme Switcher di dalam Drawer
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: Text(
                    'Suasana Tema',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppThemePreset.values.map((preset) {
                      final isSelected = themeState.themePreset == preset;
                      final previewTheme = themeState.isDarkMode
                          ? AppTheme.getDarkTheme(preset)
                          : AppTheme.getLightTheme(preset);
                      return InkWell(
                        key: Key('drawer_theme_${preset.storageKey}'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () =>
                            context.read<ThemeState>().setThemePreset(preset),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.dividerColor,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: previewTheme.colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                preset.label.split(' ').first,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                SwitchListTile(
                  key: const Key('drawer_dark_mode_switch'),
                  secondary: Icon(
                    themeState.isDarkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: const Text('Mode Gelap'),
                  value: themeState.isDarkMode,
                  onChanged: (value) =>
                      context.read<ThemeState>().toggleDarkMode(value),
                ),

                const Divider(height: 16),

                ListTile(
                  key: const Key('drawer_settings_tile'),
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Pengaturan'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SettingsPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  key: const Key('drawer_logout_tile'),
                  leading: Icon(
                    Icons.logout_rounded,
                    color: (theme.brightness == Brightness.dark
      ? const Color(0xFFF87171)
      : palette.danger),
                  ),
                  title: Text(
                    'Keluar',
                    style: TextStyle(color: (theme.brightness == Brightness.dark
      ? const Color(0xFFF87171)
      : palette.danger)),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmLogout(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
