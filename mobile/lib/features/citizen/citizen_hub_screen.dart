import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'citizen_data.dart';
import 'report_wizard_screen.dart';
import 'my_reports_screen.dart';

class CitizenHubScreen extends StatefulWidget {
  const CitizenHubScreen({super.key});

  @override
  State<CitizenHubScreen> createState() => _CitizenHubScreenState();
}

class _CitizenHubScreenState extends State<CitizenHubScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    final page = _tab == 0
        ? _CitizenDashboard(
            onNewReport: _newReport, onReports: () => setState(() => _tab = 1))
        : MyReportsScreen(onReportChanged: () => setState(() {}));
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const Icon(Icons.alt_route_rounded, color: AppTheme.lime),
          const SizedBox(width: 9),
          const Text('RDRPS'),
          const SizedBox(width: 12),
          if (!compact)
            Text('CITIZEN',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.lime,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800)),
        ]),
        actions: [
          if (!compact)
            TextButton.icon(
              onPressed: () => setState(() => _tab = 0),
              icon: const Icon(Icons.space_dashboard_outlined,
                  color: AppTheme.stone),
              label:
                  const Text('Home', style: TextStyle(color: AppTheme.stone)),
            ),
          if (!compact)
            TextButton.icon(
              onPressed: () => setState(() => _tab = 1),
              icon:
                  const Icon(Icons.assignment_outlined, color: AppTheme.stone),
              label: const Text('My reports',
                  style: TextStyle(color: AppTheme.stone)),
            ),
          IconButton(
              tooltip: 'Notifications',
              onPressed: _showNotifications,
              icon: const Icon(Icons.notifications_none)),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Profile and settings',
              onPressed: _showProfile,
              icon: const CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.lime,
                foregroundColor: AppTheme.graphite,
                child: Text('AH',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ),
          ),
        ],
        bottom: compact
            ? PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Row(children: [
                    Expanded(
                      child: _CitizenTabButton(
                        selected: _tab == 0,
                        icon: Icons.space_dashboard_outlined,
                        label: 'Home',
                        onPressed: () => setState(() => _tab = 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CitizenTabButton(
                        selected: _tab == 1,
                        icon: Icons.assignment_outlined,
                        label: 'My reports',
                        onPressed: () => setState(() => _tab = 1),
                      ),
                    ),
                  ]),
                ),
              )
            : null,
      ),
      body: SafeArea(child: page),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              onPressed: _newReport,
              icon: const Icon(Icons.add),
              label: const Text('Report damage'))
          : null,
    );
  }

  Future<void> _newReport() async {
    final created = await Navigator.of(context).push<CitizenReport>(
        MaterialPageRoute(builder: (_) => const ReportWizardScreen()));
    if (created != null && mounted) {
      setState(() => _tab = 1);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Report ${created.id} saved as a local preview.')));
    }
  }

  void _showNotifications() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => const SafeArea(
            child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notifications',
                          style: TextStyle(
                              fontSize: 21, fontWeight: FontWeight.bold)),
                      SizedBox(height: 18),
                      ListTile(
                          leading: Icon(Icons.update),
                          title: Text('Your F-7 report is in progress'),
                          subtitle: Text('RDR-2026-0148 • 2 hours ago')),
                      ListTile(
                          leading: Icon(Icons.verified_outlined),
                          title: Text('Report verified by the city'),
                          subtitle: Text('RDR-2026-0122 • Yesterday'))
                    ]))),
      );

  void _showProfile() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.lime,
                child: Text('AH',
                    style: TextStyle(
                        color: AppTheme.graphite, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 10),
              Text('Ammar Hassan',
                  style: Theme.of(context).textTheme.titleLarge),
              const Text('ammar@example.test'),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Account settings'),
                subtitle:
                    const Text('Demo profile and notification preferences'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                        content: Text('Account settings are a local preview.')),
                  );
                },
              ),
            ]),
          ),
        ),
      );
}

class _CitizenDashboard extends StatelessWidget {
  const _CitizenDashboard({required this.onNewReport, required this.onReports});
  final VoidCallback onNewReport;
  final VoidCallback onReports;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < 600 ? 20.0 : 36.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(horizontal, 26, horizontal, 32),
      children: [
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 16,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Good morning, Ammar',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text('Help make Islamabad roads safer.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.graphite.withValues(alpha: .7)))
              ]),
              FilledButton.icon(
                  onPressed: onNewReport,
                  icon: const Icon(Icons.add_road),
                  label: const Text('Report road damage')),
            ]),
        const SizedBox(height: 22),
        _CommunityBanner(onTap: onNewReport),
        const SizedBox(height: 25),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Your activity',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          TextButton(onPressed: onReports, child: const Text('View reports'))
        ]),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) {
          final count = constraints.maxWidth > 850
              ? 3
              : constraints.maxWidth > 520
                  ? 2
                  : 1;
          final cardWidth = (constraints.maxWidth - (count - 1) * 12) / count;
          final metrics = [
            (
              icon: Icons.assignment_outlined,
              title: 'Reports submitted',
              value: '${mockCitizenReports.reports.length}',
              caption: 'Since you joined'
            ),
            (
              icon: Icons.pending_actions,
              title: 'Being repaired',
              value:
                  '${mockCitizenReports.reports.where((r) => r.status == 'In Progress').length}',
              caption: 'Updates on the way'
            ),
            (
              icon: Icons.task_alt,
              title: 'Resolved',
              value:
                  '${mockCitizenReports.reports.where((r) => r.status == 'Completed').length}',
              caption: 'Thanks for helping'
            )
          ];
          return Wrap(spacing: 12, runSpacing: 12, children: [
            for (final item in metrics)
              SizedBox(width: cardWidth, child: _MetricTile(item: item))
          ]);
        }),
        const SizedBox(height: 26),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Recent reports',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          TextButton(onPressed: onReports, child: const Text('See all'))
        ]),
        const SizedBox(height: 8),
        for (final report in mockCitizenReports.reports.take(2))
          ReportListTile(
              report: report, onTap: () => openReportDetails(context, report)),
        const SizedBox(height: 22),
        const _HowItWorks(),
      ],
    );
  }
}

class _CitizenTabButton extends StatelessWidget {
  const _CitizenTabButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: selected ? AppTheme.lime : Colors.transparent,
          foregroundColor: selected ? AppTheme.graphite : AppTheme.stone,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
}

class _CommunityBanner extends StatelessWidget {
  const _CommunityBanner({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: AppTheme.graphite, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('See a road hazard?',
                    style: TextStyle(
                        color: AppTheme.stone,
                        fontWeight: FontWeight.w800,
                        fontSize: 19)),
                SizedBox(height: 6),
                Text('A quick report helps repair teams respond sooner.',
                    style: TextStyle(color: AppTheme.stone, height: 1.4))
              ])),
          const SizedBox(width: 12),
          IconButton.filled(
              onPressed: onTap,
              style: IconButton.styleFrom(
                  backgroundColor: AppTheme.lime,
                  foregroundColor: AppTheme.graphite),
              icon: const Icon(Icons.arrow_forward)),
        ]),
      );
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.item});
  final ({IconData icon, String title, String value, String caption}) item;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: AppTheme.lime.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(item.icon)),
            const SizedBox(width: 13),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(item.title,
                      style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 3),
                  Text(item.value,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  Text(item.caption,
                      style: Theme.of(context).textTheme.bodySmall)
                ]))
          ])));
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('How it works',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            const Wrap(spacing: 18, runSpacing: 12, children: [
              Text('1  Pin the location'),
              Text('2  Add a photo and details'),
              Text('3  Follow repair progress')
            ])
          ])));
}
