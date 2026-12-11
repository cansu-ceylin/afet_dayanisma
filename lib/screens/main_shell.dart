import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'announcements_screen.dart';
import 'emergency_screen.dart';
import 'first_aid_screen.dart';
import 'needs_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshLocation();
    });
  }

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final needBadge = s.openNearbyCount + s.pendingConfirmations;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          EmergencyScreen(
              onOpenNeeds: () => _go(1), onOpenContacts: () => _go(4)),
          const NeedsScreen(),
          const FirstAidScreen(),
          const AnnouncementsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.sos_outlined),
              selectedIcon: Icon(Icons.sos),
              label: 'Acil'),
          NavigationDestination(
              icon: Badge(
                  isLabelVisible: needBadge > 0,
                  label: Text('$needBadge'),
                  child: const Icon(Icons.volunteer_activism_outlined)),
              selectedIcon: const Icon(Icons.volunteer_activism),
              label: 'İhtiyaçlar'),
          const NavigationDestination(
              icon: Icon(Icons.medical_services_outlined),
              selectedIcon: Icon(Icons.medical_services),
              label: 'İlk Yardım'),
          const NavigationDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign),
              label: 'Duyurular'),
          const NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Kişiler'),
        ],
      ),
    );
  }
}
