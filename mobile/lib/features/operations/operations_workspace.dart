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

class _AdminWorkspace extends StatefulWidget {
  const _AdminWorkspace({super.key, required this.refresh});
  final VoidCallback refresh;

  @override
  State<_AdminWorkspace> createState() => _AdminWorkspaceState();
}

class _AdminWorkspaceState extends State<_AdminWorkspace> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = mockRoadWork.items
        .where((item) => item.status == 'Pending Review')
        .where((item) {
      final query = _search.text.trim().toLowerCase();
      return query.isEmpty ||
          item.id.toLowerCase().contains(query) ||
          item.issue.toLowerCase().contains(query) ||
          item.road.toLowerCase().contains(query) ||
          item.area.toLowerCase().contains(query);
    }).toList();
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
                  '${mockRoadWork.items.where((i) => i.status == 'Verified' || i.status == 'Assigned' || i.status == 'In Progress' || i.status == 'Completed').length}',
              icon: Icons.verified_outlined
            ),
            (
              label: 'High risk',
              value: '${pending.where((i) => i.safetyRisk >= 4).length}',
              icon: Icons.warning_amber_outlined
            )
          ]),
          const SizedBox(height: 22),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search reports, roads or IDs',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          for (final item in pending)
            _AdminReportCard(item: item, onChanged: widget.refresh),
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
                  TextButton(
                      onPressed: () => _resolve(context, 'Rejected'),
                      child: const Text('Reject')),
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
            Navigator.pop(context);
            onChanged();
          }));

  void _verify(BuildContext context) {
    item.status = 'Verified';
    onChanged();
  }

  void _resolve(BuildContext context, String status) => showDialog<void>(
      context: context,
      builder: (context) => _ResolutionDialog(
            item: item,
            status: status,
            onConfirm: (reason) {
              item.status = status;
              item.notes = reason;
              Navigator.pop(context);
              onChanged();
            },
          ));
}

class _ResolutionDialog extends StatefulWidget {
  const _ResolutionDialog({
    required this.item,
    required this.status,
    required this.onConfirm,
  });

  final RoadWorkItem item;
  final String status;
  final ValueChanged<String> onConfirm;

  @override
  State<_ResolutionDialog> createState() => _ResolutionDialogState();
}

class _ResolutionDialogState extends State<_ResolutionDialog> {
  final _reason = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('${widget.status} report?'),
        content: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${widget.item.id} • ${widget.item.road}'),
            if (widget.status == 'Duplicate') ...[
              const SizedBox(height: 12),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.content_copy),
                title: Text('Possible match: RDR-2026-0138'),
                subtitle: Text('Murree Road • Blue Area'),
              ),
            ],
            const SizedBox(height: 10),
            TextFormField(
              controller: _reason,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: widget.status == 'Duplicate'
                    ? 'Match notes'
                    : 'Rejection reason',
              ),
              validator: (value) => widget.status == 'Rejected' &&
                      (value == null || value.trim().length < 5)
                  ? 'Enter a short reason'
                  : null,
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                widget.onConfirm(_reason.text.trim());
              }
            },
            child: Text('Confirm ${widget.status.toLowerCase()}'),
          ),
        ],
      );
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
                Row(children: [
                  Expanded(
                    child: Container(
                      height: 82,
                      decoration: BoxDecoration(
                        color: AppTheme.stone,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map_outlined),
                          SizedBox(height: 4),
                          Text('Location preview'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 82,
                      decoration: BoxDecoration(
                        color: AppTheme.lime.withValues(alpha: .25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined),
                          SizedBox(height: 4),
                          Text('Sample photo'),
                        ],
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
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
  final _search = TextEditingController();
  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = mockRoadWork.items
        .where((i) => i.status == 'Verified')
        .where(_matchesSearch)
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    final assigned = mockRoadWork.items
        .where((i) =>
            i.status == 'Assigned' ||
            i.status == 'In Progress' ||
            i.status == 'Completed')
        .where(_matchesSearch)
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
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search road, area or report ID',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Team availability',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final team in mockRoadWork.teams)
              Chip(
                avatar: const Icon(Icons.groups_outlined, size: 17),
                label: Text(
                    '$team • ${mockRoadWork.items.where((i) => i.team == team && i.status != 'Completed').length} open'),
              ),
          ]),
          const SizedBox(height: 14),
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

  bool _matchesSearch(RoadWorkItem item) {
    final query = _search.text.trim().toLowerCase();
    return query.isEmpty ||
        item.id.toLowerCase().contains(query) ||
        item.road.toLowerCase().contains(query) ||
        item.area.toLowerCase().contains(query) ||
        item.issue.toLowerCase().contains(query);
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
                items: mockRoadWork.teams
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

class _CrewWorkspace extends StatefulWidget {
  const _CrewWorkspace({super.key, required this.refresh});
  final VoidCallback refresh;

  @override
  State<_CrewWorkspace> createState() => _CrewWorkspaceState();
}

class _CrewWorkspaceState extends State<_CrewWorkspace>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamItems = mockRoadWork.items
        .where((i) =>
            (i.team == 'Alpha Road Crew' || i.team == 'Beta Asphalt Team'))
        .toList();
    final tasks = teamItems
        .where((i) => i.status == 'Assigned' || i.status == 'In Progress')
        .toList();
    final history = teamItems.where((i) => i.status == 'Completed').toList();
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
          Card(
              child: Column(children: [
            TabBar(controller: _tabs, tabs: const [
              Tab(text: 'Open tasks'),
              Tab(text: 'Task history'),
            ]),
            SizedBox(
                height: 480,
                child: TabBarView(controller: _tabs, children: [
                  tasks.isEmpty
                      ? const _EmptyMessage(
                          icon: Icons.task_alt,
                          text: 'No open tasks are assigned to your team.')
                      : ListView(padding: const EdgeInsets.all(12), children: [
                          for (final task in tasks)
                            _CrewTaskCard(item: task, onChanged: widget.refresh)
                        ]),
                  history.isEmpty
                      ? const _EmptyMessage(
                          icon: Icons.history,
                          text: 'Completed tasks will appear here.')
                      : ListView(padding: const EdgeInsets.all(12), children: [
                          for (final task in history)
                            _AssignmentSummary(item: task)
                        ]),
                ])),
          ])),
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => _showDetails(context),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Task details'),
                ),
                FilledButton.icon(
                    onPressed: () => _update(context),
                    icon: Icon(item.status == 'Assigned'
                        ? Icons.play_arrow
                        : Icons.check),
                    label: Text(item.status == 'Assigned'
                        ? 'Start work'
                        : 'Mark complete')),
              ],
            )
          ])));

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.issue,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('${item.id} • ${item.road}, ${item.area}'),
            const SizedBox(height: 14),
            _AssignmentSummary(item: item),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.stone,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_outlined, size: 30),
                  SizedBox(height: 5),
                  Text('Map location preview'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
                'Task notes: ${item.notes.isEmpty ? 'No updates yet.' : item.notes}'),
          ]),
        ),
      ),
    );
  }

  void _update(BuildContext context) {
    final completing = item.status == 'In Progress';
    showDialog<String>(
      context: context,
      builder: (context) => _TaskUpdateDialog(completing: completing),
    ).then((notes) {
      if (notes == null) return;
      item.status = completing ? 'Completed' : 'In Progress';
      item.notes = notes;
      onChanged();
    });
  }
}

class _TaskUpdateDialog extends StatefulWidget {
  const _TaskUpdateDialog({required this.completing});
  final bool completing;

  @override
  State<_TaskUpdateDialog> createState() => _TaskUpdateDialogState();
}

class _TaskUpdateDialogState extends State<_TaskUpdateDialog> {
  final _notes = TextEditingController();
  bool _beforePhoto = false;
  bool _afterPhoto = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.completing ? 'Complete repair' : 'Start repair'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Work notes',
                hintText: 'Add a short field update',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => setState(() => _beforePhoto = !_beforePhoto),
              icon: Icon(_beforePhoto
                  ? Icons.check_circle
                  : Icons.camera_alt_outlined),
              label: Text(
                  _beforePhoto ? 'Before photo attached' : 'Add before photo'),
            ),
            if (widget.completing)
              OutlinedButton.icon(
                onPressed: () => setState(() => _afterPhoto = !_afterPhoto),
                icon: Icon(_afterPhoto
                    ? Icons.check_circle
                    : Icons.add_a_photo_outlined),
                label: Text(
                    _afterPhoto ? 'After photo attached' : 'Add after photo'),
              ),
            const Text('Photo controls attach local preview state only.'),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _notes.text.trim()),
            child: Text(widget.completing ? 'Complete task' : 'Start task'),
          ),
        ],
      );
}

class _PlannerWorkspace extends StatefulWidget {
  const _PlannerWorkspace({super.key});

  @override
  State<_PlannerWorkspace> createState() => _PlannerWorkspaceState();
}

class _PlannerWorkspaceState extends State<_PlannerWorkspace> {
  String _selectedArea = 'All areas';

  @override
  Widget build(BuildContext context) {
    final areas = mockRoadWork.items.map((i) => i.area).toSet().toList()
      ..sort();
    final reports = mockRoadWork.items
        .where((i) => _selectedArea == 'All areas' || i.area == _selectedArea)
        .toList();
    final total = reports.length;
    final open = reports
        .where((i) =>
            i.status != 'Completed' &&
            i.status != 'Rejected' &&
            i.status != 'Duplicate')
        .length;
    final completed = reports.where((i) => i.status == 'Completed').length;
    final delayed = reports.where((i) => i.delayed).length;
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
          DropdownButtonFormField<String>(
            initialValue: _selectedArea,
            decoration: const InputDecoration(
              labelText: 'Service area',
              prefixIcon: Icon(Icons.filter_alt_outlined),
            ),
            items: [
              const DropdownMenuItem(
                  value: 'All areas', child: Text('All areas')),
              ...areas.map(
                  (area) => DropdownMenuItem(value: area, child: Text(area))),
            ],
            onChanged: (value) =>
                setState(() => _selectedArea = value ?? 'All areas'),
          ),
          const SizedBox(height: 14),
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
                    for (final area in (_selectedArea == 'All areas'
                        ? areas
                        : [_selectedArea]))
                      _AreaBar(
                          area: area,
                          count: reports.where((i) => i.area == area).length,
                          max: reports.isEmpty ? 1 : reports.length)
                  ]))),
          const SizedBox(height: 22),
          Text('Priority hotspots',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final item
              in reports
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
          for (final team in mockRoadWork.teams)
            Card(
                child: ListTile(
                    leading: const Icon(Icons.groups_outlined),
                    title: Text(team),
                    trailing: Text(
                        '${reports.where((i) => i.team == team && i.status != 'Completed').length} open'))),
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
