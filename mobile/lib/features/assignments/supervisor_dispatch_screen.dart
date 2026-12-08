// Supervisor Dispatch screen placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';

class SupervisorDispatchScreen extends ConsumerWidget {
  const SupervisorDispatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispatch Queue'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning),
            onPressed: () => context.go('/supervisor/delayed'),
            tooltip: 'Delayed Tasks',
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              tabs: const [
                Tab(text: 'Prioritized Queue'),
                Tab(text: 'Delayed'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildQueueList(),
                  _buildDelayedList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.priorityCritical,
              child: Text('RDR-${2026 - index}'),
            ),
            title: Text('Jinnah Avenue - Pothole'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Critical • Score: 92.5'),
                Text('Sector F-10 • Safety Risk: 5/5'),
              ],
            ),
            trailing: FilledButton(
              onPressed: () => _showAssignDialog(context),
              child: const Text('Assign'),
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildDelayedList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 2,
      itemBuilder: (context, index) {
        return Card(
          color: Colors.red.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red,
              child: const Icon(Icons.warning, color: Colors.white),
            ),
            title: Text('Murree Road - Crack'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('High • Score: 78.2'),
                Text('Target: 2026-12-05 (3 days overdue)'),
              ],
            ),
            trailing: Chip(
              label: const Text('DELAYED'),
              backgroundColor: Colors.red.withOpacity(0.2),
              labelStyle: const TextStyle(color: Colors.red, fontSize: 10),
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  void _showAssignDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Repair Team'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Repair Team'),
              items: [
                'Alpha Road Crew',
                'Beta Asphalt Team',
                'Gamma Maintenance'
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {},
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Target Date',
                hintText: 'YYYY-MM-DD',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Assign')),
        ],
      ),
    );
  }
}
