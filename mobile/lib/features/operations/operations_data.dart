import 'package:flutter/material.dart';

class RoadWorkItem {
  RoadWorkItem({
    required this.id,
    required this.road,
    required this.area,
    required this.issue,
    required this.severity,
    required this.score,
    required this.safetyRisk,
    required this.reported,
    this.status = 'Pending Review',
    this.team,
    this.targetDate,
    this.notes = '',
  });

  final String id;
  final String road;
  final String area;
  final String issue;
  String severity;
  double score;
  int safetyRisk;
  final DateTime reported;
  String status;
  String? team;
  DateTime? targetDate;
  String notes;

  bool get delayed =>
      targetDate != null &&
      targetDate!.isBefore(DateTime.now()) &&
      status != 'Completed';
}

class MockRoadWorkRepository {
  MockRoadWorkRepository._();

  static final instance = MockRoadWorkRepository._();

  List<RoadWorkItem> items = _createSamples();

  List<String> get teams => const [
        'Alpha Road Crew',
        'Beta Asphalt Team',
        'Gamma Maintenance',
      ];

  void reset() => items = _createSamples();

  static List<RoadWorkItem> _createSamples() => [
        RoadWorkItem(
            id: 'RDR-2026-0152',
            road: 'Jinnah Avenue',
            area: 'F-7',
            issue: 'Deep pothole near bus stop',
            severity: 'Critical',
            score: 92.5,
            safetyRisk: 5,
            reported: DateTime(2026, 12, 7)),
        RoadWorkItem(
            id: 'RDR-2026-0149',
            road: 'Khattak Road',
            area: 'G-10',
            issue: 'Cracked road surface',
            severity: 'High',
            score: 78.2,
            safetyRisk: 4,
            reported: DateTime(2026, 12, 6)),
        RoadWorkItem(
            id: 'RDR-2026-0146',
            road: 'Service Road East',
            area: 'I-8',
            issue: 'Damaged manhole cover',
            severity: 'High',
            score: 73.8,
            safetyRisk: 5,
            reported: DateTime(2026, 12, 5),
            status: 'Verified'),
        RoadWorkItem(
            id: 'RDR-2026-0142',
            road: 'College Road',
            area: 'F-7',
            issue: 'Surface wear and loose gravel',
            severity: 'Medium',
            score: 52.4,
            safetyRisk: 2,
            reported: DateTime(2026, 12, 1),
            status: 'Assigned',
            team: 'Alpha Road Crew',
            targetDate: DateTime(2026, 12, 12)),
        RoadWorkItem(
            id: 'RDR-2026-0138',
            road: 'Murree Road',
            area: 'Blue Area',
            issue: 'Long road crack',
            severity: 'High',
            score: 72.1,
            safetyRisk: 3,
            reported: DateTime(2026, 11, 29),
            status: 'In Progress',
            team: 'Beta Asphalt Team',
            targetDate: DateTime(2026, 12, 5)),
        RoadWorkItem(
            id: 'RDR-2026-0131',
            road: 'Street 12',
            area: 'I-8',
            issue: 'Pothole at intersection',
            severity: 'Medium',
            score: 48.6,
            safetyRisk: 3,
            reported: DateTime(2026, 11, 24),
            status: 'Completed',
            team: 'Alpha Road Crew',
            targetDate: DateTime(2026, 12, 2)),
        RoadWorkItem(
            id: 'RDR-2026-0127',
            road: 'Ataturk Avenue',
            area: 'F-6',
            issue: 'Uneven patch repair',
            severity: 'Low',
            score: 31.2,
            safetyRisk: 1,
            reported: DateTime(2026, 11, 21),
            status: 'Verified'),
      ];
}

final mockRoadWork = MockRoadWorkRepository.instance;

Color workStatusColor(String status) => switch (status) {
      'Pending Review' => const Color(0xFF756C5B),
      'Verified' => const Color(0xFF655C8A),
      'Assigned' => const Color(0xFF315F8C),
      'In Progress' => const Color(0xFF315F8C),
      'Completed' => const Color(0xFF36724A),
      'Rejected' || 'Duplicate' => const Color(0xFF9B3E37),
      _ => const Color(0xFF2B2B2B),
    };

Color workSeverityColor(String severity) => switch (severity) {
      'Critical' => const Color(0xFF9B3E37),
      'High' => const Color(0xFFAD5E25),
      'Medium' => const Color(0xFF756C2A),
      _ => const Color(0xFF36724A),
    };

String shortDate(DateTime? date) {
  if (date == null) return 'Not set';
  return '${date.day.toString().padLeft(2, '0')} ${const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ][date.month - 1]}';
}
