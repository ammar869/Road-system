// My Reports screen placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/report/new'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: 3, // TODO: Replace with actual data
        itemBuilder: (context, index) {
          final statuses = ['pending_review', 'verified', 'completed'];
          final status = statuses[index];
          return Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.statusColor(status),
                child: Text('RDR-${2026 - index}'),
              ),
              title: Text('Jinnah Avenue - Pothole'),
              subtitle:
                  Text('Status: ${status.replaceAll('_', ' ').toUpperCase()}'),
              trailing: Chip(
                label: Text(status.replaceAll('_', ' ').toUpperCase()),
                backgroundColor: AppTheme.statusColor(status).withOpacity(0.2),
                labelStyle: TextStyle(
                    color: AppTheme.statusColor(status), fontSize: 10),
              ),
              onTap: () => context.go('/reports/report-$index'),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/report/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
