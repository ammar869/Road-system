import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'role_dashboard.dart';
import '../citizen/citizen_hub_screen.dart';
import '../operations/operations_workspace.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedRole = 0;

  static const _roles = <({String name, String subtitle, IconData icon})>[
    (
      name: 'Citizen',
      subtitle: 'Report and follow road issues',
      icon: Icons.person_outline
    ),
    (
      name: 'Admin',
      subtitle: 'Review and verify reports',
      icon: Icons.fact_check_outlined
    ),
    (
      name: 'Supervisor',
      subtitle: 'Dispatch repair work',
      icon: Icons.assignment_ind_outlined
    ),
    (
      name: 'Repair Team',
      subtitle: 'Track assigned field tasks',
      icon: Icons.construction_outlined
    ),
    (
      name: 'Planner',
      subtitle: 'Explore area maintenance',
      icon: Icons.insights_outlined
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    final role = _roles[_selectedRole];
    return Scaffold(
      appBar: _selectedRole == 0
          ? null
          : AppBar(
              title: const Text('RDRPS'),
              actions: [
                if (_selectedRole != 0) ...[
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => _showNotifications(context, role.name),
                    icon: const Icon(Icons.notifications_none),
                  ),
                  IconButton(
                    tooltip: 'Profile and settings',
                    onPressed: () => _showProfile(context, role.name),
                    icon: const Icon(Icons.account_circle_outlined),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: Text('MOCK DATA PREVIEW',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.lime,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            )),
                  ),
                ),
              ],
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (!compact)
              NavigationRail(
                selectedIndex: _selectedRole,
                onDestinationSelected: (index) =>
                    setState(() => _selectedRole = index),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final item in _roles)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.icon),
                      label: Text(item.name),
                    ),
                ],
              ),
            Expanded(
              child: _selectedRole == 0
                  ? const CitizenHubScreen()
                  : _selectedRole >= 1
                      ? OperationsWorkspace(role: role.name)
                      : RoleDashboard(
                          key: ValueKey(_selectedRole),
                          role: role.name,
                          subtitle: role.subtitle,
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: compact
          ? NavigationBar(
              selectedIndex: _selectedRole,
              onDestinationSelected: (index) =>
                  setState(() => _selectedRole = index),
              destinations: [
                for (final item in _roles)
                  NavigationDestination(
                      icon: Icon(item.icon),
                      label: item.name == 'Repair Team' ? 'Crew' : item.name),
              ],
            )
          : null,
    );
  }

  void _showNotifications(BuildContext context, String role) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$role notifications',
                style: Theme.of(context).textTheme.titleLarge),
            const ListTile(
              leading: Icon(Icons.update),
              title: Text('Work queue updated'),
              subtitle: Text('Sample activity • Today'),
            ),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('You are viewing demo data'),
              subtitle: Text('Changes are kept only during this session.'),
            ),
          ]),
        ),
      ),
    );
  }

  void _showProfile(BuildContext context, String role) {
    var notificationsEnabled = true;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.lime,
                  child: Icon(Icons.person, color: AppTheme.graphite)),
              const SizedBox(height: 10),
              Text('Demo $role', style: Theme.of(context).textTheme.titleLarge),
              const Text('profile@example.test'),
              const SizedBox(height: 12),
              SwitchListTile(
                value: notificationsEnabled,
                onChanged: (value) =>
                    setSheetState(() => notificationsEnabled = value),
                title: const Text('Notifications'),
                secondary: const Icon(Icons.notifications_outlined),
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Appearance'),
                subtitle: const Text('Stone, Graphite and Lime theme'),
                onTap: () => Navigator.pop(context),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
