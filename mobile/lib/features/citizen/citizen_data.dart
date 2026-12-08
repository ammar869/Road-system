import 'package:flutter/material.dart';

class CitizenReport {
  CitizenReport({
    required this.id,
    required this.title,
    required this.area,
    required this.road,
    required this.severity,
    this.category = 'Pothole',
    required this.status,
    required this.date,
    required this.description,
  });

  final String id;
  final String title;
  final String area;
  final String road;
  final String severity;
  final String category;
  String status;
  final DateTime date;
  final String description;
}

class MockCitizenReportRepository {
  MockCitizenReportRepository._();

  static final instance = MockCitizenReportRepository._();

  List<CitizenReport> reports = _createSamples();

  void reset() => reports = _createSamples();

  static List<CitizenReport> _createSamples() => [
        CitizenReport(
          id: 'RDR-2026-0148',
          title: 'Deep pothole near bus stop',
          area: 'F-7',
          road: 'Jinnah Super Market Road',
          severity: 'High',
          status: 'In Progress',
          date: DateTime(2026, 12, 6),
          description:
              'A deep pothole in the left lane is causing vehicles to swerve near the bus stop.',
        ),
        CitizenReport(
          id: 'RDR-2026-0122',
          title: 'Cracked road surface',
          area: 'G-10',
          road: 'Khattak Road',
          severity: 'Medium',
          status: 'Verified',
          date: DateTime(2026, 12, 2),
          description: 'Long cracks are spreading across one lane of the road.',
        ),
        CitizenReport(
          id: 'RDR-2026-0091',
          title: 'Damaged manhole cover',
          area: 'I-8',
          road: 'Service Road East',
          severity: 'Critical',
          status: 'Completed',
          date: DateTime(2026, 11, 28),
          description: 'The cover is broken and sits below the road surface.',
        ),
      ];
}

const islamabadAreas = <String, List<String>>{
  'F-6': ['Nazimuddin Road', 'Ataturk Avenue', 'School Road'],
  'F-7': ['Jinnah Super Market Road', 'College Road', 'F-7 Markaz Road'],
  'G-10': ['Khattak Road', 'Service Road North', 'G-10 Markaz Road'],
  'I-8': ['Service Road East', 'I-8 Markaz Road', 'Street 12'],
  'Blue Area': ['Jinnah Avenue', 'Faisal Avenue', 'Khayaban-e-Iqbal'],
};

final mockCitizenReports = MockCitizenReportRepository.instance;

Color reportStatusColor(String status) => switch (status) {
      'Completed' => const Color(0xFF36724A),
      'In Progress' => const Color(0xFF315F8C),
      'Verified' => const Color(0xFF655C8A),
      _ => const Color(0xFF756C5B),
    };
