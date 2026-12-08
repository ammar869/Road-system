// Report Detail screen placeholder
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';

class ReportDetailScreen extends ConsumerWidget {
  final String reportId;

  const ReportDetailScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Report $reportId')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Stepper
            _buildStatusStepper(),
            const SizedBox(height: 24),

            // Report Info
            _buildInfoCard(),
            const SizedBox(height: 16),

            // Priority Badge
            _buildPriorityCard(),
            const SizedBox(height: 16),

            // Photos
            _buildPhotosSection(),
            const SizedBox(height: 16),

            // Status History
            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusStepper() {
    const steps = [
      ('Pending Review', true),
      ('Verified', true),
      ('Assigned', false),
      ('In Progress', false),
      ('Completed', false),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status Timeline',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 16),
            ...steps.asMap().entries.map((entry) {
              final index = entry.key;
              final (title, completed) = entry.value;
              final isLast = index == steps.length - 1;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: completed ? AppTheme.graphite : AppTheme.stone,
                          border:
                              Border.all(color: AppTheme.graphite, width: 2),
                          shape: BoxShape.circle,
                        ),
                        child: completed
                            ? const Icon(Icons.check,
                                size: 14, color: AppTheme.stone)
                            : null,
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 40,
                          color: completed ? AppTheme.graphite : AppTheme.stone,
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text(
                        title,
                        style: TextStyle(
                          fontWeight:
                              completed ? FontWeight.w600 : FontWeight.normal,
                          color: completed
                              ? AppTheme.graphite
                              : AppTheme.graphite.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Report Details',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 12),
            _infoRow('Report ID', 'RDR-2026-0042'),
            _infoRow('Road', 'Jinnah Avenue'),
            _infoRow('Area', 'Sector F-10'),
            _infoRow('Category', 'Pothole'),
            _infoRow('Severity', 'High', valueColor: AppTheme.severityHigh),
            _infoRow('Safety Risk', 'Level 3/5'),
            _infoRow('Description',
                'Deep pothole near pedestrian crossing, causing risk to cyclists'),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityCard() {
    return Card(
      color: AppTheme.priorityHigh.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.priorityHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('72.75',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.graphite)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Priority Score',
                      style:
                          TextStyle(color: AppTheme.graphite.withOpacity(0.7))),
                  const Text('HIGH',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.graphite)),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: 0.7275,
                    backgroundColor: AppTheme.stone,
                    valueColor:
                        const AlwaysStoppedAnimation(AppTheme.priorityHigh),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Photos',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: List.generate(
                    2,
                    (index) => Container(
                          width: 120,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.stone,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppTheme.graphite.withOpacity(0.2)),
                          ),
                          child:
                              const Center(child: Icon(Icons.image, size: 40)),
                        )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status History',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 12),
            _historyItem('2026-12-01 10:30', 'Ali Khan (Citizen)',
                'Submitted report', 'pending_review'),
            _historyItem('2026-12-02 14:15', 'Admin User',
                'Verified as High severity', 'verified'),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: TextStyle(color: AppTheme.graphite.withOpacity(0.7))),
          ),
          Expanded(
              child: Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.w500, color: valueColor))),
        ],
      ),
    );
  }

  Widget _historyItem(String date, String user, String action, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppTheme.statusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(action,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Text('$user • $date',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.graphite.withOpacity(0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
