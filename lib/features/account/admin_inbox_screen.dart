import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../checkin/checkin_models.dart';

class AdminInboxScreen extends StatefulWidget {
  const AdminInboxScreen({super.key, required this.store});

  final SteadfastStore store;

  @override
  State<AdminInboxScreen> createState() => _AdminInboxScreenState();
}

class _AdminInboxScreenState extends State<AdminInboxScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _expandedIds = {};

  ValidationStage? _selectedStage;
  ValidationStatus? _selectedStatus;
  int _viewMode = 0; // 0 = Validation Feed, 1 = Survey Answers

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _query => _searchCtrl.text.trim().toLowerCase();

  String _formatTimestamp(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm:$ss';
  }

  List<ValidationEvent> _filterEvents(List<ValidationEvent> allEvents) {
    return allEvents.where((event) {
      if (_selectedStage != null && event.stage != _selectedStage) {
        return false;
      }
      if (_selectedStatus != null && event.status != _selectedStatus) {
        return false;
      }
      if (_query.isEmpty) return true;
      final inHeader =
          event.title.toLowerCase().contains(_query) ||
          event.summary.toLowerCase().contains(_query) ||
          event.userEmail.toLowerCase().contains(_query) ||
          event.stage.label.toLowerCase().contains(_query) ||
          event.status.label.toLowerCase().contains(_query);
      if (inHeader) return true;
      return event.details.entries.any(
        (entry) =>
            entry.key.toLowerCase().contains(_query) ||
            entry.value.toLowerCase().contains(_query),
      );
    }).toList();
  }

  List<_SurveyRecord> _buildSurveyRecords() {
    final records = <_SurveyRecord>[
      for (final entry in widget.store.entries)
        _SurveyRecord(timestamp: entry.timestamp, entry: entry),
      for (final missed in widget.store.missedSurveys)
        _SurveyRecord(timestamp: missed.timestamp, missed: missed),
    ];

    records.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (_query.isEmpty) return records;

    return records.where((record) {
      final entry = record.entry;
      if (entry != null) {
        final triggersJoined = entry.triggers.join(' ').toLowerCase();
        return entry.period.label.toLowerCase().contains(_query) ||
            entry.mood.label.toLowerCase().contains(_query) ||
            entry.note.toLowerCase().contains(_query) ||
            triggersJoined.contains(_query) ||
            'day ${entry.dayNumber}'.contains(_query) ||
            (entry.stayedClean ? 'clean' : 'slipped').contains(_query);
      }
      final missed = record.missed!;
      return missed.reason.toLowerCase().contains(_query) ||
          missed.note.toLowerCase().contains(_query) ||
          'missed'.contains(_query) ||
          'day ${missed.dayNumber}'.contains(_query);
    }).toList();
  }

  Map<String, dynamic> _eventToJsonMap(ValidationEvent event) {
    return {
      'id': event.id,
      'timestamp': event.timestamp.toIso8601String(),
      'stage': event.stage.label,
      'status': event.status.label,
      'userEmail': event.userEmail,
      'title': event.title,
      'summary': event.summary,
      'details': event.details,
    };
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
  }

  Future<void> _copySingleEvent(
    BuildContext context,
    ValidationEvent event,
  ) async {
    final jsonText = const JsonEncoder.withIndent('  ')
        .convert(_eventToJsonMap(event));
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (!context.mounted) return;
    _showSnack(context, 'Event JSON copied to clipboard.');
  }

  Future<void> _copyFilteredReport(
    BuildContext context,
    List<ValidationEvent> events,
  ) async {
    if (events.isEmpty) {
      _showSnack(context, 'No events to copy right now.');
      return;
    }
    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'totalEvents': events.length,
      'events': events.map(_eventToJsonMap).toList(),
    };
    final jsonText = const JsonEncoder.withIndent('  ').convert(payload);
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (!context.mounted) return;
    _showSnack(context, 'Copied ${events.length} validation event(s) as JSON.');
  }

  Future<void> _confirmClearLogs(BuildContext context) async {
    if (widget.store.validationEvents.isEmpty) {
      _showSnack(context, 'Validation inbox is already empty.');
      return;
    }
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('Clear validation logs?'),
            content: const Text(
              'This clears the Validation Feed entries from memory. '
              'Your check-in history and saved payment cards stay intact.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.rose,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Clear Logs'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !context.mounted) return;
    _expandedIds.clear();
    widget.store.clearValidationLogs();
    _showSnack(context, 'Validation logs cleared.');
  }

  void _resetFilters() {
    setState(() {
      _selectedStage = null;
      _selectedStatus = null;
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final filteredEvents = _filterEvents(widget.store.validationEvents);
        final surveyRecords = _buildSurveyRecords();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.background,
            title: const Text('Validation & Survey Inbox'),
            actions: [
              IconButton(
                tooltip: 'Copy filtered events as JSON',
                onPressed: () => _copyFilteredReport(context, filteredEvents),
                icon: const Icon(Icons.copy_all_rounded),
              ),
              IconButton(
                tooltip: 'Clear validation logs',
                onPressed: () => _confirmClearLogs(context),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _buildSecurityBanner(),
                    const SizedBox(height: AppSpacing.md),
                    _buildKpiSection(),
                    const SizedBox(height: AppSpacing.md),
                    _buildViewSwitcher(),
                    const SizedBox(height: AppSpacing.md),
                    _buildSearchField(),
                    if (_viewMode == 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _buildStageFilters(),
                      const SizedBox(height: AppSpacing.xs),
                      _buildStatusFilters(),
                      const SizedBox(height: AppSpacing.md),
                      _buildResultsHeader(
                        count: filteredEvents.length,
                        total: widget.store.validationEvents.length,
                        label: 'event',
                        hasActiveFilters:
                            _selectedStage != null ||
                            _selectedStatus != null ||
                            _query.isNotEmpty,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (filteredEvents.isEmpty)
                        _buildEmptyState(
                          icon: Icons.inbox_rounded,
                          title: widget.store.validationEvents.isEmpty
                              ? 'No validation events yet'
                              : 'No events match your filters',
                          subtitle: widget.store.validationEvents.isEmpty
                              ? 'Sign up, sign in, edit your profile, change settings, submit a survey, or validate a card to see records arrive here.'
                              : 'Try clearing your search text or selecting All stages/statuses.',
                          showReset:
                              _selectedStage != null ||
                              _selectedStatus != null ||
                              _query.isNotEmpty,
                        )
                      else
                        ...filteredEvents.map(
                          (event) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildEventCard(context, event),
                          ),
                        ),
                    ] else ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildSurveySummaryBar(),
                      const SizedBox(height: AppSpacing.md),
                      _buildResultsHeader(
                        count: surveyRecords.length,
                        total: widget.store.totalSurveyResponses,
                        label: 'response',
                        hasActiveFilters: _query.isNotEmpty,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (surveyRecords.isEmpty)
                        _buildEmptyState(
                          icon: Icons.assignment_turned_in_rounded,
                          title: widget.store.totalSurveyResponses == 0
                              ? 'No survey responses yet'
                              : 'No responses match your search',
                          subtitle: widget.store.totalSurveyResponses == 0
                              ? 'Morning/Night check-ins and missed-day barrier surveys will appear here with full answers.'
                              : 'Clear your search query to see all submitted survey answers.',
                          showReset: _query.isNotEmpty,
                        )
                      else
                        ...surveyRecords.map(
                          (record) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildSurveyCard(record),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecurityBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.35)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: AppColors.amber, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Owner Preview (Milestone 1 local data): tracks validation checks from Sign Up through Payment Card. '
              'Raw passwords, full card numbers, and CVVs are never recorded. '
              'Connect Supabase with admin-only access before production launch.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiSection() {
    final total = widget.store.validationEvents.length;
    final passed = widget.store.passedValidationCount;
    final failed = widget.store.failedValidationCount;
    final surveys = widget.store.totalSurveyResponses;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 460;
        final tiles = [
          _KpiTile(
            label: 'Total Events',
            value: '$total',
            color: AppColors.textPrimary,
          ),
          _KpiTile(
            label: 'Validated',
            value: '$passed',
            color: AppColors.emeraldBright,
          ),
          _KpiTile(
            label: 'Failed',
            value: '$failed',
            color: failed > 0 ? AppColors.rose : AppColors.textSecondary,
          ),
          _KpiTile(label: 'Surveys', value: '$surveys', color: AppColors.amber),
        ];

        if (isCompact) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: tiles[0]),
                  const SizedBox(width: 10),
                  Expanded(child: tiles[1]),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: tiles[2]),
                  const SizedBox(width: 10),
                  Expanded(child: tiles[3]),
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: 10),
            Expanded(child: tiles[1]),
            const SizedBox(width: 10),
            Expanded(child: tiles[2]),
            const SizedBox(width: 10),
            Expanded(child: tiles[3]),
          ],
        );
      },
    );
  }

  Widget _buildViewSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SwitcherButton(
              label:
                  'Validation Feed (${widget.store.validationEvents.length})',
              selected: _viewMode == 0,
              onTap: () => setState(() => _viewMode = 0),
            ),
          ),
          Expanded(
            child: _SwitcherButton(
              label: 'Survey Answers (${widget.store.totalSurveyResponses})',
              selected: _viewMode == 1,
              onTap: () => setState(() => _viewMode = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchCtrl,
      style: const TextStyle(color: AppColors.textPrimary),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: _viewMode == 0
            ? 'Search email, stage, card brand, error, or detail...'
            : 'Search mood, trigger, barrier reason, or note...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchCtrl.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
      ),
    );
  }

  Widget _buildStageFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'All Stages',
            selected: _selectedStage == null,
            activeColor: AppColors.emeraldBright,
            onTap: () => setState(() => _selectedStage = null),
          ),
          ...ValidationStage.values.map(
            (stage) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _FilterPill(
                label: stage.label,
                selected: _selectedStage == stage,
                activeColor: AppColors.emeraldBright,
                onTap: () => setState(() {
                  _selectedStage = _selectedStage == stage ? null : stage;
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'All Statuses',
            selected: _selectedStatus == null,
            activeColor: AppColors.amber,
            onTap: () => setState(() => _selectedStatus = null),
          ),
          ...ValidationStatus.values.map(
            (status) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _FilterPill(
                label: status.label,
                selected: _selectedStatus == status,
                activeColor: status.color,
                onTap: () => setState(() {
                  _selectedStatus = _selectedStatus == status ? null : status;
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader({
    required int count,
    required int total,
    required String label,
    required bool hasActiveFilters,
  }) {
    final noun = count == 1 ? label : '${label}s';
    return Row(
      children: [
        Expanded(
          child: Text(
            'Showing $count of $total $noun',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (hasActiveFilters)
          TextButton.icon(
            onPressed: _resetFilters,
            icon: const Icon(Icons.filter_list_off_rounded, size: 16),
            label: const Text('Clear filters', style: TextStyle(fontSize: 12)),
          ),
      ],
    );
  }

  Widget _buildEventCard(BuildContext context, ValidationEvent event) {
    final isExpanded = _expandedIds.contains(event.id);
    final statusColor = event.status.color;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded
              ? statusColor.withValues(alpha: 0.5)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          setState(() {
            if (isExpanded) {
              _expandedIds.remove(event.id);
            } else {
              _expandedIds.add(event.id);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(event.stage.icon, color: statusColor, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                event.status.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          event.summary,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              event.stage.label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.emeraldBright,
                              ),
                            ),
                            Text(
                              event.userEmail,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              _formatTimestamp(event.timestamp),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 12),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'VALIDATION & PAYLOAD DETAILS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...event.details.entries.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 132,
                                child: Text(
                                  item.key,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  item.value,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: item.value == 'Failed'
                                        ? AppColors.rose
                                        : item.value.startsWith('Passed')
                                        ? AppColors.emeraldBright
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _copySingleEvent(context, event),
                    icon: const Icon(
                      Icons.content_copy_rounded,
                      size: 16,
                      color: AppColors.emeraldBright,
                    ),
                    label: const Text(
                      'Copy Event JSON',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.emeraldBright,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurveySummaryBar() {
    final cleanCount = widget.store.entries.where((e) => e.stayedClean).length;
    final slippedCount = widget.store.entries
        .where((e) => !e.stayedClean)
        .length;
    final missedCount = widget.store.missedSurveys.length;

    return Row(
      children: [
        Expanded(
          child: _KpiTile(
            label: 'Clean Check-Ins',
            value: '$cleanCount',
            color: AppColors.emeraldBright,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiTile(
            label: 'Slipped',
            value: '$slippedCount',
            color: slippedCount > 0 ? AppColors.amber : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiTile(
            label: 'Missed Surveys',
            value: '$missedCount',
            color: missedCount > 0 ? AppColors.rose : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSurveyCard(_SurveyRecord record) {
    final entry = record.entry;
    if (entry != null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(entry.mood.icon, color: entry.mood.color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Day ${entry.dayNumber} · ${entry.period.label}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (entry.stayedClean
                                ? AppColors.emeraldBright
                                : AppColors.rose)
                            .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    entry.stayedClean ? 'Clean' : 'Slipped',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: entry.stayedClean
                          ? AppColors.emeraldBright
                          : AppColors.rose,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Mood: ${entry.mood.label}  ·  Urge: ${entry.urgeLevel}/5  ·  ${_formatTimestamp(entry.timestamp)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            if (entry.triggers.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: entry.triggers
                    .map(
                      (t) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (entry.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  entry.note,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final missed = record.missed!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.rose.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_outlined, color: AppColors.rose, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Day ${missed.dayNumber} · Missed-Day Survey',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                _formatTimestamp(missed.timestamp),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Barrier reason: ${missed.reason}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          if (missed.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                missed.note,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool showReset,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          if (showReset) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _resetFilters,
              child: const Text('Reset Filters'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SurveyRecord {
  const _SurveyRecord({required this.timestamp, this.entry, this.missed});

  final DateTime timestamp;
  final CheckInEntry? entry;
  final MissedDaySurvey? missed;
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitcherButton extends StatelessWidget {
  const _SwitcherButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.emerald.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.emerald.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.emeraldBright : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? activeColor : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? activeColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
