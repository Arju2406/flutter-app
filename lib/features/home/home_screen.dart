import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import 'home_bloc.dart';

class HomeScreen extends StatelessWidget {
  final PlatformRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(repository)..add(HomeLoadRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading || (state.status == HomeStatus.initial)) {
          return const PlatformScaffold(title: 'Thought Leadership', subtitle: 'Loading your portfolio…', body: LoadingView());
        }
        if (state.status == HomeStatus.error && state.data == null) {
          return PlatformScaffold(
            title: 'Thought Leadership',
            body: ErrorStateView(
              message: state.error ?? 'Something went wrong',
              onRetry: () => context.read<HomeBloc>().add(HomeLoadRequested()),
            ),
          );
        }
        final data = state.data ?? {};
        return _HomeContent(data: data);
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  final Map<String, dynamic> data;

  const _HomeContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PlatformRepository>();
    final counts = Map<String, dynamic>.from(data['counts'] ?? {});
    final lifecycle = Map<String, dynamic>.from(data['lifecycle'] ?? {});
    final funnel = (data['funnel'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final attention = (data['attention'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final topIdeas = (data['top_ideas'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final maturity = Map<String, dynamic>.from(data['benefit_maturity'] ?? {});
    final greeting = data['greeting']?.toString() ?? 'Good morning';
    final today = DateFormat('EEEE, d MMMM').format(DateTime.now());

    return PlatformScaffold(
      title: 'Thought Leadership',
      subtitle: '$greeting · $today',
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<HomeBloc>().add(HomeRefreshRequested());
          await Future<void>.delayed(const Duration(milliseconds: 700));
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          children: [
            _HeroCard(counts: counts, lifecycle: lifecycle),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: KpiTile(
                    label: 'Active problems',
                    value: '${counts['problems'] ?? 0}',
                    foot: 'quantified and owned',
                    icon: Icons.explore_outlined,
                    accent: AppColors.discover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KpiTile(
                    label: 'Ideas in flight',
                    value: '${counts['ideas'] ?? 0}',
                    foot: '${counts['conquered'] ?? 0} conquered',
                    icon: Icons.lightbulb_outline,
                    accent: AppColors.think,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: KpiTile(
                    label: 'POCs running',
                    value: '${counts['running'] ?? 0}',
                    foot: '${counts['pocs'] ?? 0} in workspace',
                    icon: Icons.rocket_launch_outlined,
                    accent: AppColors.conquer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KpiTile(
                    label: 'Validated net benefit',
                    value: formatMoney((data['net_validated'] as num?)?.toDouble() ?? 0, compact: true),
                    foot: '${counts['validated_count'] ?? data['validated_count'] ?? 0} validated cases',
                    icon: Icons.workspace_premium_outlined,
                    accent: AppColors.amplify,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeading(
              title: 'Innovation funnel',
              icon: Icons.filter_alt_outlined,
              actionLabel: 'Insights',
              onAction: () => pushInsights(context, repo),
            ),
            AppCard(
              child: Column(
                children: [
                  FunnelChart(items: funnel),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniMetric(
                          label: 'Hours saved / year',
                          value: NumberFormat.decimalPattern().format((data['hours_validated'] as num?)?.toInt() ?? 0),
                        ),
                      ),
                      Expanded(
                        child: _MiniMetric(
                          label: 'Realization rate',
                          value: '${data['realization_rate'] ?? 0}%',
                        ),
                      ),
                      Expanded(
                        child: _MiniMetric(
                          label: 'Pipeline',
                          value: formatMoney((data['pipeline'] as num?)?.toDouble() ?? 0, compact: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionHeading(
              title: 'Needs attention',
              icon: Icons.warning_amber_outlined,
              actionLabel: '${attention.length}',
              onAction: () {},
            ),
            if (attention.isEmpty)
              const AppCard(
                child: Text('No escalations. Everything is inside its SLA.', style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
              )
            else
              ...attention.take(5).map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        padding: const EdgeInsets.all(13),
                        onTap: item['id'] != null
                            ? () => pushRecord(context, repo, item['collection']?.toString() ?? 'problems', item['id'].toString())
                            : null,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title']?.toString() ?? '',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.35),
                                  ),
                                  if ((item['sub']?.toString() ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item['sub'].toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item['meta']?.toString() ?? '',
                              style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 10),
            SectionHeading(
              title: 'Highest-potential ideas',
              icon: Icons.lightbulb_outline,
              actionLabel: 'Explore',
              onAction: () => pushCollection(context, repo, collection: 'ideas', title: 'Explore Ideas'),
            ),
            ...topIdeas.map(
              (idea) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(13),
                  onTap: () => pushRecord(context, repo, 'ideas', idea['id'].toString()),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.think.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.think),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cleanTitle(idea['_display_title']?.toString() ?? idea['Idea Title']?.toString() ?? ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${idea['Idea Owner'] ?? ''} · ${(idea['Expected Hours Saved'] ?? 0)} h/mo',
                              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      StatusChip(text: idea['Board Stage']?.toString(), small: true),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            SectionHeading(title: 'Benefit maturity', icon: Icons.workspace_premium_outlined),
            AppCard(
              child: Column(
                children: maturity.entries.map((entry) {
                  final total = maturity.values.fold<int>(0, (a, b) => a + (b is num ? b.toInt() : 0));
                  final value = entry.value is num ? (entry.value as num).toInt() : 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(entry.key, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                            Text('$value', style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ProgressLine(
                          fraction: total == 0 ? 0 : value / total,
                          color: entry.key == 'Validated' || entry.key == 'Realized' ? AppColors.success : AppColors.warning,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFE9F9F1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC8F0DF)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_outlined, size: 17, color: AppColors.success),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Estimated, measured, validated and realized benefits stay visibly distinct — never blended.',
                      style: TextStyle(fontSize: 11.5, color: Color(0xFF065F46), height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final Map<String, dynamic> counts;
  final Map<String, dynamic> lifecycle;

  const _HeroCard({required this.counts, required this.lifecycle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111C33), Color(0xFF1E1B4B)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x33111C33), blurRadius: 22, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: const Text(
                  'INNOVATION PORTFOLIO',
                  style: TextStyle(color: Color(0xFFC7D2FE), fontSize: 8.5, fontWeight: FontWeight.w800, letterSpacing: 0.9),
                ),
              ),
              const Spacer(),
              const Icon(Icons.auto_awesome, color: Color(0xFF7DD3FC), size: 18),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'From meaningful problem\nto proven, reusable outcome.',
            style: TextStyle(color: Colors.white, fontSize: 20, height: 1.22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          const SizedBox(height: 7),
          Text(
            '${counts['problems'] ?? 0} problems · ${counts['ideas'] ?? 0} ideas · ${counts['pocs'] ?? 0} POCs, all connected to owners, baselines and evidence.',
            style: const TextStyle(color: Color(0xFFB6C6E4), fontSize: 11.5, height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _stagePill('Discover', lifecycle['discover'], AppColors.discover),
              _stagePill('Think', lifecycle['think'], AppColors.think),
              _stagePill('Challenge', lifecycle['challenge'], AppColors.challenge),
              _stagePill('Conquer', lifecycle['conquer'], AppColors.conquer),
              _stagePill('Amplify', lifecycle['amplify'], AppColors.amplify),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stagePill(String label, dynamic value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 14, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF93A6C4), fontSize: 8.5, fontWeight: FontWeight.w600),
          ),
          Text(
            '${value ?? 0}',
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.muted)),
      ],
    );
  }
}
