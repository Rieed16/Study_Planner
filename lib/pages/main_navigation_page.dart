import 'package:flutter/material.dart';

import '../widgets/floating_nav_bar.dart';
import 'dashboard_page.dart';
import 'notes_page.dart';
import 'schedule_page.dart';
import 'settings_page.dart';
import 'study_hub_page.dart';
import 'tasks_page.dart';

/// Halaman navigasi utama dengan menu bawah melayang (6 tab).
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  static const List<Widget> _pages = [
    DashboardPage(),
    NotesPage(),
    SchedulePage(),
    TasksPage(),
    StudyHubPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        // HeroMode mencegah FAB dari tab tersembunyi bentrok saat pindah halaman.
        children: [
          for (var i = 0; i < _pages.length; i++)
            HeroMode(enabled: i == _currentIndex, child: _pages[i]),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          FloatingNavItem(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            label: 'Dashboard',
          ),
          FloatingNavItem(
            icon: Icons.note_alt_outlined,
            activeIcon: Icons.note_alt_rounded,
            label: 'Catatan',
          ),
          FloatingNavItem(
            icon: Icons.calendar_today_outlined,
            activeIcon: Icons.calendar_today_rounded,
            label: 'Jadwal',
          ),
          FloatingNavItem(
            icon: Icons.check_circle_outline,
            activeIcon: Icons.check_circle_rounded,
            label: 'Tugas',
          ),
          FloatingNavItem(
            icon: Icons.school_outlined,
            activeIcon: Icons.school_rounded,
            label: 'Belajar',
          ),
          FloatingNavItem(
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings_rounded,
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}