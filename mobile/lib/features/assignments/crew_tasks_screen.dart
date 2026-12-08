// Crew Tasks screen placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';

class CrewTasksScreen extends ConsumerWidget {
  const CrewTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Tasks'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Assigned'),
              Tab(text: 'In Progress'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTaskList('assigned'),
            _buildTaskList('in_progress'),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList(String status) {
    final tasks = status == 'assigned' ? 3 : 2;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks,
      itemBuilder: (context, index) {
        final isDelayed = index == 0;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: isDelayed ? Colors.red.withOpacity(0.05) : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: status == 'assigned'
                  ? AppTheme.statusAssigned
                  : AppTheme.statusInProgress,
              child: Text('RDR-${2026 - index}'),
            ),
            title: Text('Jinnah Avenue - Pothole'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('High Priority • Target: 2026-12-10'),
                if (isDelayed)
                  Text('DELAYED - 2 days overdue',
                      style: const TextStyle(
                          color: Colors.red, fontWeight: FontWeight.w600)),
              ],
            ),
            trailing: FilledButton(
              onPressed: () => _showStatusDialog(context, status),
              child: Text(status == 'assigned' ? 'Start' : 'Complete'),
            ),
            isThreeLine: isDelayed,
            onTap: () => _showTaskDetail(context),
          ),
        );
      },
    );
  }

  void _showStatusDialog(BuildContext context, String currentStatus) {
    final nextStatus =
        currentStatus == 'assigned' ? 'in_progress' : 'completed';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mark as ${nextStatus.replaceAll('_', ' ').toUpperCase()}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            if (nextStatus == 'completed')
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.camera_alt),
                label: const Text('Add Proof Photo'),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Mark $nextStatus')),
        ],
      ),
    );
  }

  void _showTaskDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Task Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _detailRow('Report ID', 'RDR-2026-0042'),
              _detailRow('Road', 'Jinnah Avenue'),
              _detailRow('Category', 'Pothole'),
              _detailRow('Severity', 'High', valueColor: AppTheme.severityHigh),
              _detailRow('Priority', '72.75 (High)',
                  valueColor: AppTheme.priorityHigh),
              _detailRow('Target Date', '2026-12-10'),
              _detailRow('Assigned', '2026-12-05 09:00'),
              const SizedBox(height: 16),
              const Text('Location',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: AppTheme.stone,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.graphite.withOpacity(0.2)),
                ),
                child: const Center(child: Text('Map View - TODO')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
              width: 100,
              child: Text(label,
                  style: TextStyle(color: AppTheme.graphite.withOpacity(0.7)))),
          Expanded(
              child: Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.w500, color: valueColor))),
        ],
      ),
    );
  }
}
