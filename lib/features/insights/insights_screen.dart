import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import 'insights_bloc.dart';

class InsightsScreen extends StatelessWidget {
  final PlatformRepository repository;

  const InsightsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InsightsBloc(repository)..add(InsightsLoadRequested()),
      child: _InsightsView(repository: repository),
    );
  }
}

class _InsightsView extends StatelessWidget {
  final PlatformRepository repository;

  const _InsightsView({required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InsightsBloc, InsightsState>(
      builder: (context, state) {
        return PlatformScaffold(
          title: 'Leadership Dashboard',
          subtitle: 'Insights · portfolio, proof and attention',
          showBack: true,
          body: state.status == InsightsStatus.loading
              ? const LoadingView(message: 'Calculating portfolio insights…')
              : state.status == InsightsStatus.error
                  ? ErrorStateView(
                      message: state.error ?? 'Could not load insights',
                      onRetry: () => context.read<InsightsBloc>().add(InsightsLoadRequested()),
                    )
                  : _Content(data: state.data ?? {}),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  final Map<String, dynamic> data;

  const _Content({required this.data});

  @override
  Widget build(BuildContext context) {
    final funnel = (data['funnel'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final conversions = (data['conversions'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final buCounts = (data['bu_counts'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final attention = (data['attention'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final maturity = (data['benefit_maturity'] as Map?)?.map((k, v) => MapEntry(k.toString(), v)) ?? {};
    final time = Map<String, dynamic>.from(data['time_measures'] ?? {});
    final net = (data['net_validated'] as num?)?.toDouble() ?? 0;
    final pipeline = (data['pipeline'] as num?)?.toDouble() ?? 0;
    final hours = (data['hours_validated'] as num?)?.toInt() ?? 0;
    final repo = context.read<PlatformRepository>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
      children: [
        Row(
          children: [
            Expanded(
              child: KpiTile(
                label: 'Pipeline value',
                value: formatMoney(pipeline, compact: true),
                foot: 'estimated net annual',
                icon: Icons.trending_up,
                accent: AppColors.insights,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: KpiTile(
                label: 'Validated net',
                value: formatMoney(net, compact: true),
                foot: '${data['validated_count'] ?? 0} benefit cases',
                icon: Icons.verified_outlined,
                accent: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: KpiTile(
                label: 'Realization rate',
                value: '${data['realization_rate'] ?? 0}%',
                foot: 'validated vs pipeline',
                icon: Icons.gps_fixed,
                accent: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: KpiTile(
                label: 'Hours saved / yr',
                value: NumberFormat.decimalPattern().format(hours),
                foot: 'validated benefits',
                icon: Icons.schedule,
                accent: AppColors.challenge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SectionHeading(title: 'Innovation funnel', icon: Icons.filter_alt_outlined),
        AppCard(
          child: Column(
            children: [
              FunnelChart(items: funnel),
              const Divider(height: 18),
              ...conversions.map(
                (row) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${row['from']} → ${row['to']}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
                        ),
                      ),
                      Text(
                        '${row['pct']}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 60,
                        child: ProgressLine(fraction: ((row['pct'] as num?) ?? 0) / 100, height: 4),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionHeading(title: 'Ideas by business unit', icon: Icons.bar_chart),
        AppCard(child: MiniBars(items: buCounts, valueKey: 'ideas')),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Avg POC duration', style: TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${time['avg_poc_weeks'] ?? 0} weeks', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Open risks', style: TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${time['open_risks'] ?? 0}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('POCs completed', style: TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${time['completed'] ?? 0}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SectionHeading(title: 'Benefit maturity', icon: Icons.workspace_premium_outlined),
        AppCard(
          child: Column(
            children: maturity.entries.map((entry) {
              final total = maturity.values.fold<int>(0, (a, b) => a + ((b as num?)?.toInt() ?? 0));
              final value = (entry.value as num?)?.toInt() ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(entry.key, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                        Text('$value', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ProgressLine(
                      fraction: total == 0 ? 0 : value / total,
                      color: entry.key == 'Validated' || entry.key == 'Realized' ? AppColors.success : AppColors.warning,
                      height: 5,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        SectionHeading(title: 'Leadership attention', icon: Icons.warning_amber_outlined),
        if (attention.isEmpty)
          const AppCard(child: Text('No exceptions. The portfolio is inside its guardrails.', style: TextStyle(fontSize: 12, color: AppColors.muted)))
        else
          ...attention.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                onTap: item['id'] != null
                    ? () => pushRecord(context, repo, item['collection']?.toString() ?? 'problems', item['id'].toString())
                    : null,
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: (item['tone'] == 'red' ? AppColors.danger : AppColors.warning).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        iconForModule(item['icon']?.toString() ?? 'alert'),
                        size: 15,
                        color: item['tone'] == 'red' ? AppColors.danger : AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item['title']?.toString() ?? '', maxLines: 2, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.35)),
                          Text(item['meta']?.toString() ?? '', style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        const AppCard(
          color: Color(0xFFF5FDF9),
          borderColor: Color(0xFFC8F0DF),
          child: Text(
            'Estimated, measured, validated and realized benefits stay visibly distinct. Only independently validated outcomes reduce the realization gap.',
            style: TextStyle(fontSize: 11, color: Color(0xFF065F46), height: 1.5),
          ),
        ),
      ],
    );
  }
}
