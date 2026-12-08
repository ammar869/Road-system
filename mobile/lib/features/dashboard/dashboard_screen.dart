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
      appBar: AppBar(
        title: const Text('RDRPS'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
      bottomNavigationBar: compact && _selectedRole != 0
          ? NavigationBar(
              selectedIndex: _selectedRole,
              onDestinationSelected: (index) =>
                  setState(() => _selectedRole = index),
              destinations: [
                for (final item in _roles)
                  NavigationDestination(
                      icon: Icon(item.icon), label: item.name),
              ],
            )
          : null,
    );
  }
}
