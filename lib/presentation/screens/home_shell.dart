import 'package:flutter/material.dart';
import 'package:mlmbuddy/presentation/screens/appointment_screen.dart';
import 'package:mlmbuddy/presentation/screens/company_commons_screen.dart';
import 'package:mlmbuddy/presentation/screens/outreach_queue_screen.dart';
import 'package:mlmbuddy/presentation/screens/pipeline_screen.dart';
import 'package:mlmbuddy/presentation/screens/pure_list_screen.dart';
import 'package:mlmbuddy/presentation/screens/social_content_screen.dart';
import 'package:mlmbuddy/presentation/widgets/dashboard_header.dart';

class HomeShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeShell({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      PureListScreen(onStartOutreach: () => setState(() => _currentIndex = 2)),
      PipelineScreen(onStartOutreach: () => setState(() => _currentIndex = 2)),
      const OutreachQueueScreen(),
      const SocialContentScreen(),
      const CompanyCommonsScreen(),
      const AppointmentScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          DashboardHeader(
            onToggleTheme: widget.onToggleTheme,
            isDarkMode: widget.isDarkMode,
            onOpenSocialHub: () => setState(() => _currentIndex = 3),
            showStats: _currentIndex != 0,
          ),
          Expanded(child: screens[_currentIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined),
            selectedIcon: Icon(Icons.contacts_rounded),
            label: 'Pure List',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_kanban_outlined),
            selectedIcon: Icon(Icons.view_kanban_rounded),
            label: 'Pipeline',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded),
            label: 'Outreach',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt_rounded),
            label: 'Social',
          ),
          NavigationDestination(
            icon: Icon(Icons.hub_outlined),
            selectedIcon: Icon(Icons.hub_rounded),
            label: 'Commons',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }
}
