import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/auth_bloc.dart';
import 'record_detail_bloc.dart';
import 'record_form_screen.dart';

class RecordDetailScreen extends StatelessWidget {
  final PlatformRepository repository;
  final String collection;
  final String recordId;

  const RecordDetailScreen({
    super.key,
    required this.repository,
    required this.collection,
    required this.recordId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordDetailBloc(repository, collection, recordId)..add(DetailLoadRequested()),
      child: _DetailView(repository: repository, collection: collection),
    );
  }
}

class _DetailView extends StatefulWidget {
  final PlatformRepository repository;
  final String collection;

  const _DetailView({required this.repository, required this.collection});

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  final _comment = TextEditingController();
  int _tab = 0;
  bool _showAll = false;
  String? _lastError;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  static const _prefixToCollection = {
    'PRB': 'problems', 'IDEA': 'ideas', 'EVA': 'evaluations', 'RDY': 'readiness',
    'POC': 'pocs', 'EXP': 'experiments', 'ARC': 'architectures', 'RSK': 'risks',
    'DEP': 'dependencies', 'DEC': 'decisions', 'MET': 'metrics', 'BEN': 'benefits',
    'STY': 'stories', 'ACC': 'accelerators', 'AGT': 'agents', 'CNV': 'canvases',
    'DSC': 'discussions', 'COL': 'collabRequests', 'WF': 'workflows', 'MD': 'masterdata',
    'ACL': 'access', 'AIG': 'aigovernance', 'COA': 'coachSessions', 'SIM': 'similarityReviews',
  };

  void _openRef(String value) {
    final match = RegExp(r'[A-Z]{2,4}-\d+').firstMatch(value);
    if (match == null) return;
    final id = match.group(0)!;
    final prefix = id.split('-').first;
    final target = _prefixToCollection[prefix];
    if (target != null) {
      pushRecord(context, widget.repository, target, id);
    }
  }

  Future<void> _edit(DetailState state) async {
    if (state.meta == null || state.record == null) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          repository: widget.repository,
          collection: state.record!.collection,
          meta: state.meta,
          existing: state.record,
        ),
      ),
    );
    if (result == true && mounted) {
      context.read<RecordDetailBloc>().add(DetailRefreshRequested());
    }
  }

  Future<void> _moveStage(DetailState state) async {
    final meta = state.meta;
    if (meta == null || meta.statusField == null) return;
    final current = meta.statusOf(state.record!);
    final stage = await showChoiceSheet(
      context,
      title: 'Move to stage',
      options: meta.statuses,
      selected: current,
    );
    if (stage != null && stage != current && mounted) {
      context.read<RecordDetailBloc>().add(DetailStageChanged(stage));
    }
  }

  Future<void> _delete(DetailState state) async {
    if (state.record == null) return;
    final ok = await confirmAction(
      context,
      title: 'Delete this record?',
      message: 'The record will be removed and the deletion will be written to the audit trail.',
      confirmLabel: 'Delete',
      danger: true,
    );
    if (!ok) return;
    try {
      await widget.repository.delete(state.record!.collection, state.record!.id);
      if (mounted) {
        showAppSnackBar(context, 'Record deleted');
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) showAppSnackBar(context, 'Could not delete: $e', error: true);
    }
  }

  void _sendComment() {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    context.read<RecordDetailBloc>().add(DetailCommentAdded(text));
    _comment.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RecordDetailBloc, DetailState>(
      listener: (context, state) {
        if (state.error != null && state.error != _lastError) {
          _lastError = state.error;
          showAppSnackBar(context, state.error!, error: true);
        }
        if (state.error == null) _lastError = null;
      },
      builder: (context, state) {
        final meta = state.meta;
        final record = state.record;
        final admin = context.watch<AuthBloc>().state.user?.isAdmin ?? false;
        final title = record != null && meta != null ? meta.titleOf(record) : 'Record';
        return PlatformScaffold(
          title: title,
          subtitle: meta?.label,
          showBack: true,
          actions: [
            if (record != null && meta != null && !meta.readOnly)
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _edit(state),
              ),
            if (record != null && meta != null)
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'stage') _moveStage(state);
                  if (value == 'delete') _delete(state);
                },
                itemBuilder: (_) => [
                  if (meta.statusField != null) const PopupMenuItem(value: 'stage', child: Text('Move stage')),
                  if (admin && !meta.readOnly)
                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.danger))),
                ],
              ),
          ],
          body: state.status == DetailStatus.loading
              ? const LoadingView(message: 'Loading record…')
              : state.status == DetailStatus.error
                  ? ErrorStateView(
                      message: state.error ?? 'Record not found',
                      onRetry: () => context.read<RecordDetailBloc>().add(DetailLoadRequested()),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => context.read<RecordDetailBloc>().add(DetailRefreshRequested()),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
                        children: [
                          _Header(meta: meta, record: record, areaColor: areaColor(meta?.area ?? '')),
                          const SizedBox(height: 12),
                          _Highlight(meta: meta, record: record),
                          const SizedBox(height: 14),
                          _TabSelector(
                            tab: _tab,
                            commentCount: record?.comments.length ?? 0,
                            activityCount: state.history.length + state.audit.length,
                            onChanged: (index) => setState(() => _tab = index),
                          ),
                          const SizedBox(height: 12),
                          if (_tab == 0) ...[
                            _OverviewFields(
                              meta: meta!,
                              record: record!,
                              showAll: _showAll,
                              onToggle: () => setState(() => _showAll = !_showAll),
                              onOpenRef: _openRef,
                            ),
                            if (state.related.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              SectionHeading(title: 'Related records', icon: Icons.link, actionLabel: '${state.related.length}', onAction: () {}),
                              ...state.related.map((item) => _RelatedTile(
                                    repository: widget.repository,
                                    item: item,
                                  )),
                            ],
                          ] else if (_tab == 1) ...[
                            _Discussion(
                              record: record!,
                              controller: _comment,
                              busy: state.busy,
                              onSend: _sendComment,
                            ),
                          ] else ...[
                            _Activity(history: state.history, audit: state.audit),
                          ],
                          if (meta?.statusField != null) ...[
                            const SizedBox(height: 18),
                            OutlinedButton.icon(
                              onPressed: () => _moveStage(state),
                              icon: const Icon(Icons.swap_horiz, size: 18),
                              label: Text('Move from “${meta!.statusOf(record!) ?? '—'}”'),
                            ),
                          ],
                        ],
                      ),
                    ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final CollectionMeta? meta;
  final RecordModel? record;
  final Color areaColor;

  const _Header({required this.meta, required this.record, required this.areaColor});

  @override
  Widget build(BuildContext context) {
    if (record == null || meta == null) return const SizedBox.shrink();
    final status = meta!.statusOf(record!);
    final owner = meta!.ownerOf(record!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: areaColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                meta!.area.toUpperCase(),
                style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: areaColor),
              ),
            ),
            const SizedBox(width: 7),
            Text(record!.id, style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (status != null) StatusChip(text: status),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          meta!.titleOf(record!),
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, height: 1.25, letterSpacing: -0.45),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            if (owner != null) ...[
              AvatarCircle(name: owner, size: 22),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  owner,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
                ),
              ),
            ],
            const Spacer(),
            const Icon(Icons.schedule, size: 13, color: AppColors.muted),
            const SizedBox(width: 4),
            Text(timeAgo(record!.updatedAt), style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
          ],
        ),
      ],
    );
  }
}

class _TabSelector extends StatelessWidget {
  final int tab;
  final int commentCount;
  final int activityCount;
  final ValueChanged<int> onChanged;

  const _TabSelector({
    required this.tab,
    required this.commentCount,
    required this.activityCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['Overview', 'Discussion ($commentCount)', 'Activity ($activityCount)'];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final selected = index == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: selected
                      ? const [BoxShadow(color: Color(0x0F101D36), blurRadius: 4, offset: Offset(0, 1))]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _OverviewFields extends StatelessWidget {
  final CollectionMeta meta;
  final RecordModel record;
  final bool showAll;
  final VoidCallback onToggle;
  final ValueChanged<String> onOpenRef;

  const _OverviewFields({
    required this.meta,
    required this.record,
    required this.showAll,
    required this.onToggle,
    required this.onOpenRef,
  });

  bool _hasValue(String name) {
    final v = record[name];
    if (v == null) return false;
    if (v is String) return v.trim().isNotEmpty;
    if (v is List) return v.isNotEmpty;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final all = meta.fields;
    final groups = <List<FieldSpec>>[
      all.take(8).toList(),
      all.skip(8).take(10).toList(),
      all.skip(18).toList(),
    ];
    final titles = ['Core information', 'Details & evidence', 'Impact & governance'];
    final icons = [Icons.description_outlined, Icons.layers_outlined, Icons.verified_user_outlined];
    final populated = all.where((f) => _hasValue(f.name)).length;

    return Column(
      children: [
        Row(
          children: [
            Text(
              showAll ? 'All ${all.length} fields' : '$populated populated fields',
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            TextButton(
              onPressed: onToggle,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(showAll ? 'Populated only' : 'Show all fields', style: const TextStyle(fontSize: 11)),
            ),
          ],
        ),
        ...List.generate(groups.length, (index) {
          final fields = groups[index].where((f) => showAll || _hasValue(f.name)).toList();
          if (fields.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(15, 13, 15, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icons[index], size: 15, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Text(titles[index], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 6),
                      Text('${fields.length}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ...fields.map((field) => _FieldRow(
                        meta: meta,
                        record: record,
                        field: field,
                        showEmpty: showAll,
                        onOpenRef: onOpenRef,
                      )),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  final CollectionMeta meta;
  final RecordModel record;
  final FieldSpec field;
  final bool showEmpty;
  final ValueChanged<String> onOpenRef;

  const _FieldRow({
    required this.meta,
    required this.record,
    required this.field,
    required this.showEmpty,
    required this.onOpenRef,
  });

  @override
  Widget build(BuildContext context) {
    final value = record[field.name];
    final empty = value == null || (value is String && value.trim().isEmpty) || (value is List && value.isEmpty);
    if (empty && !showEmpty) return const SizedBox.shrink();
    final isStatus = meta.statusField == field.name;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line.withOpacity(0.65))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.name,
            style: const TextStyle(fontSize: 9.5, color: AppColors.muted, fontWeight: FontWeight.w600, letterSpacing: 0.2),
          ),
          const SizedBox(height: 3),
          if (empty)
            const Text('—', style: TextStyle(fontSize: 12.5, color: AppColors.muted))
          else if (isStatus)
            Align(alignment: Alignment.centerLeft, child: StatusChip(text: value.toString(), small: true))
          else if (value is bool)
            Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(text: value ? 'Yes' : 'No', small: true),
            )
          else if (value is List)
            _ListValue(field: field, values: value.map((e) => e.toString()).toList())
          else if (value is num || RegExp(r'^\d+(\.\d+)?$').hasMatch(value.toString()))
            Text(
              formatFieldValue(field, value is num ? value : num.tryParse(value.toString()) ?? value),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
            )
          else if (field.control == 'lookup')
            GestureDetector(
              onTap: () => onOpenRef(value.toString()),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      value.toString(),
                      style: const TextStyle(fontSize: 12.5, color: AppColors.primary, fontWeight: FontWeight.w600, height: 1.4),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.open_in_new, size: 12, color: AppColors.primary),
                ],
              ),
            )
          else
            Text(
              formatFieldValue(field, value),
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.inkSoft,
                height: field.control == 'textarea' ? 1.55 : 1.35,
              ),
            ),
        ],
      ),
    );
  }
}

class _ListValue extends StatelessWidget {
  final FieldSpec field;
  final List<String> values;

  const _ListValue({required this.field, required this.values});

  @override
  Widget build(BuildContext context) {
    if (field.control == 'files') {
      return Wrap(
        spacing: 5,
        runSpacing: 5,
        children: values
            .map((v) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.attach_file, size: 11, color: AppColors.muted),
                      const SizedBox(width: 3),
                      Flexible(child: Text(v, style: const TextStyle(fontSize: 10.5))),
                    ],
                  ),
                ))
            .toList(),
      );
    }
    if (field.name.toLowerCase().contains('milestone') || field.name.toLowerCase().contains('task')) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: values
            .map((v) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Icon(Icons.circle, size: 4, color: AppColors.muted),
                      ),
                      const SizedBox(width: 6),
                      Expanded(child: Text(v, style: const TextStyle(fontSize: 11.5, height: 1.4))),
                    ],
                  ),
                ))
            .toList(),
      );
    }
    return TagWrap(values: values);
  }
}

class _Highlight extends StatelessWidget {
  final CollectionMeta? meta;
  final RecordModel? record;

  const _Highlight({required this.meta, required this.record});

  @override
  Widget build(BuildContext context) {
    if (meta == null || record == null) return const SizedBox.shrink();
    final key = record!.collection;

    if (key == 'pocs') {
      final progress = (record!['Progress'] as num?)?.toDouble() ?? 0;
      final health = record!['Health']?.toString();
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Delivery progress', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted)),
                const Spacer(),
                if (health != null) StatusChip(text: health, small: true),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(child: ProgressLine(fraction: progress / 100, color: statusColor(health))),
                const SizedBox(width: 9),
                Text('${progress.toInt()}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              ],
            ),
            if ((record!['Objective / Hypothesis']?.toString() ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                record!['Objective / Hypothesis'].toString(),
                style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft, height: 1.5),
              ),
            ],
          ],
        ),
      );
    }

    if (key == 'benefits') {
      final net = record!['Net Annual Benefit'];
      final hours = record!['Monthly / Annual Hours Saved'];
      final payback = record!['Payback Period'];
      return AppCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _Metric(label: 'Net annual benefit', value: net is num ? formatMoney(net) : '$net')),
                Expanded(child: _Metric(label: 'Hours saved', value: '$hours')),
                Expanded(child: _Metric(label: 'Payback', value: payback is num ? '${payback.toStringAsFixed(1)} mo' : '$payback')),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(text: record!['Benefit Maturity']?.toString()),
            ),
          ],
        ),
      );
    }

    if (key == 'evaluations' || key == 'readiness') {
      final score = (record![key == 'evaluations' ? 'Overall Score' : 'Overall Readiness'] as num?)?.toDouble() ?? 0;
      final decision = record![key == 'evaluations' ? 'Decision' : 'Human Decision']?.toString();
      return AppCard(
        child: Row(
          children: [
            SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: (score / 5).clamp(0.0, 1.0),
                    strokeWidth: 5,
                    backgroundColor: const Color(0xFFEEF1F7),
                    color: score >= 4 ? AppColors.success : score >= 3 ? AppColors.primary : AppColors.warning,
                  ),
                  Text(score.toStringAsFixed(1), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    key == 'evaluations' ? 'Overall evaluation score' : 'Overall readiness',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  const Text('Average of the assessment dimensions', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ],
              ),
            ),
            if (decision != null) StatusChip(text: decision, small: true),
          ],
        ),
      );
    }

    if (key == 'metrics') {
      return AppCard(
        child: Row(
          children: [
            Expanded(child: _Metric(label: 'Baseline', value: '${record!['Baseline Value / Period'] ?? '—'}')),
            Expanded(child: _Metric(label: 'Actual', value: '${record!['Actual Value / Period'] ?? '—'}')),
            Expanded(child: _Metric(label: 'Improvement', value: '${record!['Improvement'] ?? 'Pending'}')),
          ],
        ),
      );
    }

    if (key == 'risks') {
      final severity = record!['Severity'];
      return AppCard(
        color: const Color(0xFFFFFBF5),
        borderColor: const Color(0xFFFBE3BD),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Severity ${severity ?? '—'} / 25',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF92400E)),
                  ),
                  if ((record!['Mitigation / Contingency']?.toString() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      record!['Mitigation / Contingency'].toString(),
                      style: const TextStyle(fontSize: 11.5, height: 1.45, color: Color(0xFF92400E)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (key == 'stories' && (record!['Validated Impact']?.toString() ?? '').isNotEmpty) {
      return AppCard(
        color: const Color(0xFFF5FDF9),
        borderColor: const Color(0xFFC8F0DF),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.verified_outlined, size: 19, color: AppColors.success),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                record!['Validated Impact'].toString(),
                style: const TextStyle(fontSize: 11.5, height: 1.5, color: Color(0xFF065F46)),
              ),
            ),
          ],
        ),
      );
    }

    if (meta!.subtitleField != null) {
      final subtitle = meta!.subtitleOf(record!);
      if (subtitle != null && subtitle.trim().isNotEmpty) {
        return AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.format_quote, size: 17, color: AppColors.muted),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, height: 1.5, color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
        );
      }
    }
    return const SizedBox.shrink();
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, height: 1.25)),
      ],
    );
  }
}

class _Discussion extends StatelessWidget {
  final RecordModel record;
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;

  const _Discussion({
    required this.record,
    required this.controller,
    required this.busy,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final comments = record.comments;
    return Column(
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(15, 6, 15, 6),
          child: comments.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: EmptyStateView(
                    title: 'Start the discussion',
                    message: 'Ask a question, share evidence or bring in an expert. Comments are visible to everyone with access.',
                    icon: Icons.chat_bubble_outline,
                  ),
                )
              : Column(
                  children: comments
                      .map((comment) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AvatarCircle(name: comment['author']?.toString() ?? 'User', size: 28),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              comment['author']?.toString() ?? 'User',
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                          Text(timeAgo(comment['at']?.toString()), style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        comment['text']?.toString() ?? '',
                                        style: const TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.inkSoft),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Add a comment, question or evidence note…'),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 46,
              height: 46,
              child: FilledButton(
                onPressed: busy ? null : onSend,
                style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                child: const Icon(Icons.arrow_upward, size: 19),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Activity extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  final List<Map<String, dynamic>> audit;

  const _Activity({required this.history, required this.audit});

  @override
  Widget build(BuildContext context) {
    final items = <Map<String, dynamic>>[
      ...history.map((h) => {
            'title': h['action']?.toString() ?? 'Updated',
            'sub': h['detail']?.toString() ?? '',
            'user': h['user']?.toString() ?? '',
            'at': h['at']?.toString() ?? '',
          }),
      ...audit.map((a) => {
            'title': a['Action']?.toString() ?? '',
            'sub': a['Old Value / New Value']?.toString() ?? '',
            'user': a['User']?.toString() ?? '',
            'at': a['createdAt']?.toString() ?? '',
            'transition': a['Workflow Transition']?.toString() ?? '',
          }),
    ];
    if (items.isEmpty) {
      return const AppCard(
        child: EmptyStateView(
          title: 'No activity yet',
          message: 'Stage changes, edits, approvals and benefit validations will appear here.',
          icon: Icons.schedule,
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.fromLTRB(15, 6, 15, 6),
      child: Column(
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(color: Color(0xFFEEF1F8), shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 13, color: AppColors.muted),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['user']} · ${item['title']}',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.4),
                      ),
                      if ((item['sub']?.toString() ?? '').isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          item['sub'].toString(),
                          style: const TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.4),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        [
                          item['at']?.toString() ?? '',
                          if ((item['transition']?.toString() ?? '') != '—') item['transition'].toString(),
                        ].where((e) => e.isNotEmpty).join(' · '),
                        style: const TextStyle(fontSize: 9, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RelatedTile extends StatelessWidget {
  final PlatformRepository repository;
  final Map<String, dynamic> item;

  const _RelatedTile({required this.repository, required this.item});

  @override
  Widget build(BuildContext context) {
    final collection = item['collection']?.toString() ?? 'problems';
    final record = Map<String, dynamic>.from(item['record'] as Map? ?? {});
    final title = cleanTitle(
      record['_display_title']?.toString() ?? record['Problem Title']?.toString() ?? record['Idea Title']?.toString() ?? record['id']?.toString() ?? 'Record',
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => pushRecord(context, repository, collection, record['id'].toString()),
        child: Row(
          children: [
            const Icon(Icons.link, size: 16, color: AppColors.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  Text(record['id']?.toString() ?? '', style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
