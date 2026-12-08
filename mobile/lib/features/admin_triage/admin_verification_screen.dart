// Admin Verification screen placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';

class AdminVerificationScreen extends ConsumerWidget {
  const AdminVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verification Queue')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5, // TODO: Replace with actual data
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.severityHigh,
                child: Text('RDR-${2026 - index}'),
              ),
              title: Text('Jinnah Avenue - Pothole'),
              subtitle: Text('High Severity • 2 nearby duplicates'),
              trailing: Chip(
                label: const Text('PENDING REVIEW'),
                backgroundColor: AppTheme.statusPendingReview.withOpacity(0.2),
                labelStyle: TextStyle(
                    color: AppTheme.statusPendingReview, fontSize: 10),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Nearby Duplicates:'),
                      const SizedBox(height: 8),
                      ListTile(
                        leading:
                            const Icon(Icons.warning, color: Colors.orange),
                        title: const Text('RDR-2026-0041 - 12m away'),
                        subtitle: const Text('Verified • High'),
                        trailing: TextButton(
                          onPressed: () {},
                          child: const Text('Mark Duplicate'),
                        ),
                      ),
                      const Divider(),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                  labelText: 'Verified Severity'),
                              items: ['Low', 'Medium', 'High', 'Critical']
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) {},
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              decoration: const InputDecoration(
                                  labelText: 'Safety Risk (1-5)'),
                              items: List.generate(5, (i) => i + 1)
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text('$e')))
                                  .toList(),
                              onChanged: (v) {},
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              child: const Text('Reject as Duplicate'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {},
                              child: const Text('Verify'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
