import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'operations_data.dart';

class OperationsWorkspace extends StatefulWidget {
  const OperationsWorkspace({super.key, required this.role});
  final String role;

  @override
  State<OperationsWorkspace> createState() => _OperationsWorkspaceState();
}

class _OperationsWorkspaceState extends State<OperationsWorkspace> {
  int _revision = 0;
  void _refresh() => setState(() => _revision++);

  @override
  Widget build(BuildContext context) {
    switch (widget.role) {
      case 'Admin':
        return _AdminWorkspace(key: ValueKey(_revision), refresh: _refresh);
      case 'Supervisor':
        return _SupervisorWorkspace(
            key: ValueKey(_revision), refresh: _refresh);
      case 'Repair Team':
        return _CrewWorkspace(key: ValueKey(_revision), refresh: _refresh);
      default:
        return _PlannerWorkspace(key: ValueKey(_revision));
    }
  }
}

class _WorkspaceFrame extends StatelessWidget {
  const _WorkspaceFrame(
      {required this.title, required this.subtitle, required this.children});
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ListView(
        padding: EdgeInsets.fromLTRB(
            width < 600 ? 20 : 36, 26, width < 600 ? 20 : 36, 36),
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.graphite.withValues(alpha: .7))),
          const SizedBox(height: 20),
          ...children
        ]);
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.values});
  final List<({String label, String value, IconData icon})> values;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final count = constraints.maxWidth > 900
            ? values.length
            : constraints.maxWidth > 560
                ? 2
                : 1;
        final width = (constraints.maxWidth - (count - 1) * 10) / count;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final item in values)
            SizedBox(
                width: width,
                child: Card(
                    child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(children: [
                          Icon(item.icon),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(item.label,
                                  style:
                                      Theme.of(context).textTheme.bodySmall)),
                          Text(item.value,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800))
                        ]))))
        ]);
      });
}

class _AdminWorkspace extends StatelessWidget {
  const _AdminWorkspace({super.key, required this.refresh});
  final VoidCallback refresh;
  @override
  Widget build(BuildContext context) {
    final pending = RoadWorkItem.items
        .where((item) => item.status == 'Pending Review')
        .toList();
    return _WorkspaceFrame(
        title: 'Verification queue',
        subtitle: 'Review incoming road reports and confirm the details.',
        children: [
          _StatsRow(values: [
            (
              label: 'Awaiting review',
              value: '${pending.length}',
              icon: Icons.rate_review_outlined
            ),
            (
              label: 'Verified today',
              value:
                  '${RoadWorkItem.items.where((i) => i.status == 'Verified' || i.status == 'Assigned' || i.status == 'In Progress' || i.status == 'Completed').length}',
              icon: Icons.verified_outlined
            ),
            (
              label: 'High risk',
              value: '${pending.where((i) => i.safetyRisk >= 4).length}',
              icon: Icons.warning_amber_outlined
            )
          ]),
          const SizedBox(height: 22),
          for (final item in pending)
            _AdminReportCard(item: item, onChanged: refresh),
          if (pending.isEmpty)
            const _EmptyMessage(
                icon: Icons.task_alt,
                text: 'All caught up. No reports need review.'),
        ]);
  }
}

class _AdminReportCard extends StatelessWidget {
  const _AdminReportCard({required this.item, required this.onChanged});
  final RoadWorkItem item;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const CircleAvatar(
                  backgroundColor: AppTheme.lime,
                  foregroundColor: AppTheme.graphite,
                  child: Icon(Icons.warning_amber_outlined)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(item.issue,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${item.road} • ${item.area} • ${item.id}',
                        style: Theme.of(context).textTheme.bodySmall)
                  ])),
              _SeverityBadge(item.severity)
            ]),
            const SizedBox(height: 12),
            Text(
                'Reported ${shortDate(item.reported)} • Safety risk ${item.safetyRisk}/5 • ${item.score.toStringAsFixed(1)} priority',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                      onPressed: () => _review(context),
                      child: const Text('Review details')),
                  TextButton(
                      onPressed: () => _resolve(context, 'Duplicate'),
                      child: const Text('Duplicate')),
                  FilledButton(
                      onPressed: () => _verify(context),
                      child: const Text('Verify report'))
                ]),
          ])));

  void _review(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) => _ReviewDialog(
          item: item,
          onSave: (severity, risk) {
            item.severity = severity;
            item.safetyRisk = risk;
            item.score = (item.score * .8) + (risk * 4);
            Navigator.pop(context);
            onChanged();
          }));

  void _verify(BuildContext context) {
    item.status = 'Verified';
    onChanged();
  }

  void _resolve(BuildContext context, String status) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
              title: Text('Mark report $status?'),
              content: Text(
                  '${item.id} will be marked as $status in this local preview.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () {
                      item.status = status;
                      Navigator.pop(context);
                      onChanged();
                    },
                    child: Text('Mark $status'))
              ]));
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.item, required this.onSave});
  final RoadWorkItem item;
  final void Function(String severity, int risk) onSave;
  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  late String severity = widget.item.severity;
  late int risk = widget.item.safetyRisk;
  @override
  Widget build(BuildContext context) => AlertDialog(
          title: const Text('Review report'),
          content: SingleChildScrollView(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(widget.item.issue,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${widget.item.road} • ${widget.item.area}'),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                    initialValue: severity,
                    decoration:
                        const InputDecoration(labelText: 'Confirm severity'),
                    items: ['Low', 'Medium', 'High', 'Critical']
                        .map((value) =>
                            DropdownMenuItem(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => severity = value ?? severity)),
                const SizedBox(height: 12),
                Text('Safety risk: $risk / 5'),
                Slider(
                    value: risk.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: '$risk',
                    onChanged: (value) => setState(() => risk = value.round()))
              ])),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => widget.onSave(severity, risk),
                child: const Text('Save review'))
          ]);
}

class _SupervisorWorkspace extends StatefulWidget {
  const _SupervisorWorkspace({super.key, required this.refresh});
  final VoidCallback refresh;
  @override
  State<_SupervisorWorkspace> createState() => _SupervisorWorkspaceState();
}

class _SupervisorWorkspaceState extends State<_SupervisorWorkspace>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = RoadWorkItem.items
        .where((i) => i.status == 'Verified')
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    final assigned = RoadWorkItem.items
        .where((i) =>
            i.status == 'Assigned' ||
            i.status == 'In Progress' ||
            i.status == 'Completed')
        .toList();
    final delayed = assigned.where((i) => i.delayed).toList();
    return _WorkspaceFrame(
        title: 'Team dispatch',
        subtitle:
            'Assign verified road repairs and keep an eye on target dates.',
        children: [
          _StatsRow(values: [
            (
              label: 'Ready to assign',
              value: '${ready.length}',
              icon: Icons.playlist_add_check
            ),
            (
              label: 'Active work',
              value: '${assigned.where((i) => i.status != 'Completed').length}',
              icon: Icons.groups_outlined
            ),
            (
              label: 'Delayed',
              value: '${delayed.length}',
              icon: Icons.event_busy_outlined
            )
          ]),
          const SizedBox(height: 18),
          Card(
              child: Column(children: [
            TabBar(controller: _tabs, tabs: const [
              Tab(text: 'Prioritized queue'),
              Tab(text: 'Assigned work')
            ]),
            SizedBox(
                height: 430,
                child: TabBarView(controller: _tabs, children: [
                  ready.isEmpty
                      ? const _EmptyMessage(
                          icon: Icons.task_alt,
                          text: 'No verified reports are waiting for a team.')
                      : ListView(padding: const EdgeInsets.all(12), children: [
                          for (final item in ready)
                            _DispatchCard(
                                item: item, onAssign: () => _assign(item))
                        ]),
                  assigned.isEmpty
                      ? const _EmptyMessage(
                          icon: Icons.assignment_outlined,
                          text: 'No repair work has been assigned yet.')
                      : ListView(padding: const EdgeInsets.all(12), children: [
                          for (final item in assigned)
                            _AssignmentSummary(item: item)
                        ]),
                ]))
          ]))
        ]);
  }

  Future<void> _assign(RoadWorkItem item) async {
    final result = await showDialog<({String team, DateTime date})>(
        context: context, builder: (_) => _AssignDialog());
    if (result != null) {
      item.team = result.team;
      item.targetDate = result.date;
      item.status = 'Assigned';
      widget.refresh();
    }
  }
}

class _DispatchCard extends StatelessWidget {
  const _DispatchCard({required this.item, required this.onAssign});
  final RoadWorkItem item;
  final VoidCallback onAssign;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
          padding: const EdgeInsets.all(15),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(item.issue,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800))),
              _SeverityBadge(item.severity)
            ]),
            const SizedBox(height: 5),
            Text('${item.road} • ${item.area} • ${item.id}'),
            const SizedBox(height: 5),
            Text(
                'Priority ${item.score.toStringAsFixed(1)}  •  Safety risk ${item.safetyRisk}/5',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                    onPressed: onAssign,
                    icon: const Icon(Icons.group_add_outlined),
                    label: const Text('Assign team')))
          ])));
}

class _AssignDialog extends StatefulWidget {
  @override
  State<_AssignDialog> createState() => _AssignDialogState();
}

class _AssignDialogState extends State<_AssignDialog> {
  String? _team;
  DateTime _date = DateTime.now().add(const Duration(days: 5));
  @override
  Widget build(BuildContext context) => AlertDialog(
          title: const Text('Assign repair team'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
                initialValue: _team,
                decoration: const InputDecoration(labelText: 'Repair team'),
                items: RoadWorkItem.teams
                    .map((team) =>
                        DropdownMenuItem(value: team, child: Text(team)))
                    .toList(),
                onChanged: (value) => setState(() => _team = value)),
            const SizedBox(height: 14),
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: const Text('Target date'),
                subtitle: Text(shortDate(_date)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: () async {
                  final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 180)));
                  if (picked != null) setState(() => _date = picked);
                })
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: _team == null
                    ? null
                    : () => Navigator.pop(context, (team: _team!, date: _date)),
                child: const Text('Assign'))
          ]);
}

class _AssignmentSummary extends StatelessWidget {
  const _AssignmentSummary({required this.item});
  final RoadWorkItem item;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
          leading: Icon(
              item.delayed ? Icons.warning_amber : Icons.handyman_outlined,
              color: item.delayed ? Colors.red.shade800 : AppTheme.graphite),
          title: Text(item.issue,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
              '${item.team ?? 'No team'} • Due ${shortDate(item.targetDate)}${item.delayed ? ' • DELAYED' : ''}'),
          trailing: _StatusPill(item.status)));
}

class _CrewWorkspace extends StatelessWidget {
  const _CrewWorkspace({super.key, required this.refresh});
  final VoidCallback refresh;
  @override
  Widget build(BuildContext context) {
    final tasks = RoadWorkItem.items
        .where((i) =>
            (i.status == 'Assigned' || i.status == 'In Progress') &&
            (i.team == 'Alpha Road Crew' || i.team == 'Beta Asphalt Team'))
        .toList();
    final active = tasks.where((i) => i.status == 'In Progress').length;
    return _WorkspaceFrame(
        title: 'Repair team tasks',
        subtitle: 'Assigned field work • Alpha and Beta crews',
        children: [
          _StatsRow(values: [
            (
              label: 'Assigned',
              value: '${tasks.where((i) => i.status == 'Assigned').length}',
              icon: Icons.assignment_outlined
            ),
            (
              label: 'In progress',
              value: '$active',
              icon: Icons.construction_outlined
            ),
            (
              label: 'Delayed',
              value: '${tasks.where((i) => i.delayed).length}',
              icon: Icons.event_busy_outlined
            )
          ]),
          const SizedBox(height: 20),
          for (final task in tasks)
            _CrewTaskCard(item: task, onChanged: refresh),
          if (tasks.isEmpty)
            const _EmptyMessage(
                icon: Icons.task_alt,
                text: 'No open tasks are assigned to your team.'),
        ]);
  }
}

class _CrewTaskCard extends StatelessWidget {
  const _CrewTaskCard({required this.item, required this.onChanged});
  final RoadWorkItem item;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(item.issue,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800))),
              _StatusPill(item.status)
            ]),
            const SizedBox(height: 4),
            Text('${item.road} • ${item.area} • ${item.id}'),
            const SizedBox(height: 10),
            Wrap(spacing: 15, runSpacing: 7, children: [
              Text('Priority ${item.score.toStringAsFixed(1)}'),
              Text('Target ${shortDate(item.targetDate)}'),
              if (item.delayed)
                const Text('Past target date',
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.w700))
            ]),
            if (item.notes.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text('Update: ${item.notes}')),
            const SizedBox(height: 12),
            Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                    onPressed: () => _update(context),
                    icon: Icon(item.status == 'Assigned'
                        ? Icons.play_arrow
                        : Icons.check),
                    label: Text(item.status == 'Assigned'
                        ? 'Start work'
                        : 'Mark complete')))
          ])));

  void _update(BuildContext context) {
    final controller = TextEditingController();
    final completing = item.status == 'In Progress';
    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
                title: Text(completing ? 'Complete repair' : 'Start repair'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: controller,
                      maxLines: 3,
                      decoration: const InputDecoration(
                          labelText: 'Work notes',
                          hintText: 'Add a short field update')),
                  if (completing)
                    Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: OutlinedButton.icon(
                            onPressed: () => ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                                    content:
                                        Text('Sample proof photo attached.'))),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Attach proof photo')))
                ]),
                actions: [
                  TextButton(
                      onPressed: () {
                        controller.dispose();
                        Navigator.pop(context);
                      },
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () {
                        item.status = completing ? 'Completed' : 'In Progress';
                        item.notes = controller.text.trim();
                        controller.dispose();
                        Navigator.pop(context);
                        onChanged();
                      },
                      child: Text(completing ? 'Complete task' : 'Start task'))
                ]));
  }
}

class _PlannerWorkspace extends StatelessWidget {
  const _PlannerWorkspace({super.key});
  @override
  Widget build(BuildContext context) {
    final total = RoadWorkItem.items.length;
    final open = RoadWorkItem.items
        .where((i) =>
            i.status != 'Completed' &&
            i.status != 'Rejected' &&
            i.status != 'Duplicate')
        .length;
    final completed =
        RoadWorkItem.items.where((i) => i.status == 'Completed').length;
    final delayed = RoadWorkItem.items.where((i) => i.delayed).length;
    final areas = RoadWorkItem.items.map((i) => i.area).toSet().toList()
      ..sort();
    return _WorkspaceFrame(
        title: 'Area maintenance',
        subtitle:
            'A snapshot of report volume and repair progress by service area.',
        children: [
          _StatsRow(values: [
            (
              label: 'Total reports',
              value: '$total',
              icon: Icons.insert_chart_outlined
            ),
            (label: 'Open', value: '$open', icon: Icons.pending_actions),
            (label: 'Completed', value: '$completed', icon: Icons.task_alt),
            (
              label: 'Delayed',
              value: '$delayed',
              icon: Icons.event_busy_outlined
            )
          ]),
          const SizedBox(height: 24),
          Text('Reports by area',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    for (final area in areas)
                      _AreaBar(
                          area: area,
                          count: RoadWorkItem.items
                              .where((i) => i.area == area)
                              .length,
                          max: RoadWorkItem.items.length)
                  ]))),
          const SizedBox(height: 22),
          Text('Priority hotspots',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final item
              in RoadWorkItem.items
                  .where((i) => i.status != 'Completed' && i.score >= 70)
                  .toList()
                ..sort((a, b) => b.score.compareTo(a.score)))
            Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text('${item.area} • ${item.road}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(item.issue),
                    trailing: _ScoreBadge(item.score))),
          const SizedBox(height: 18),
          Text('Workload by team',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final team in RoadWorkItem.teams)
            Card(
                child: ListTile(
                    leading: const Icon(Icons.groups_outlined),
                    title: Text(team),
                    trailing: Text(
                        '${RoadWorkItem.items.where((i) => i.team == team && i.status != 'Completed').length} open'))),
        ]);
  }
}

class _AreaBar extends StatelessWidget {
  const _AreaBar({required this.area, required this.count, required this.max});
  final String area;
  final int count;
  final int max;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        SizedBox(
            width: 74,
            child: Text(area,
                style: const TextStyle(fontWeight: FontWeight.w700))),
        Expanded(
            child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: count / max,
                    minHeight: 14,
                    backgroundColor: AppTheme.stone,
                    color: AppTheme.graphite))),
        const SizedBox(width: 12),
        SizedBox(
            width: 22,
            child: Text('$count',
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w800)))
      ]));
}

class _SeverityBadge extends StatelessWidget {
  const _SeverityBadge(this.severity);
  final String severity;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: workSeverityColor(severity).withValues(alpha: .13),
          borderRadius: BorderRadius.circular(20)),
      child: Text(severity,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: workSeverityColor(severity),
              fontWeight: FontWeight.w800)));
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final String status;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: workStatusColor(status).withValues(alpha: .13),
          borderRadius: BorderRadius.circular(20)),
      child: Text(status,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: workStatusColor(status), fontWeight: FontWeight.w800)));
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge(this.score);
  final double score;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: AppTheme.lime, borderRadius: BorderRadius.circular(10)),
      child: Text(score.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.w800)));
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(28),
      child: Column(children: [
        Icon(icon, size: 34),
        const SizedBox(height: 9),
        Text(text, textAlign: TextAlign.center)
      ]));
}
