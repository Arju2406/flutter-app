import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import 'similar_bloc.dart';

class SimilarScreen extends StatelessWidget {
  final PlatformRepository repository;

  const SimilarScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SimilarBloc(repository)..add(const SimilarLoadRequested()),
      child: _SimilarView(repository: repository),
    );
  }
}

class _SimilarView extends StatefulWidget {
  final PlatformRepository repository;

  const _SimilarView({required this.repository});

  @override
  State<_SimilarView> createState() => _SimilarViewState();
}

class _SimilarViewState extends State<_SimilarView> {
  bool _decisionShown = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SimilarBloc, SimilarState>(
      listener: (context, state) {
        if (state.error != null) {
          showAppSnackBar(context, state.error!, error: true);
        }
        if (state.busy) {
          _decisionShown = false;
        } else if (state.lastDecision != null && !_decisionShown) {
          _decisionShown = true;
          showAppSnackBar(context, 'Decision recorded: ${state.lastDecision}');
        }
      },
      builder: (context, state) {
        return PlatformScaffold(
          title: 'Similar Ideas',
          subtitle: 'Think · advisory duplicate detection',
          showBack: true,
          body: state.status == SimilarStatus.loading
              ? const LoadingView(message: 'Comparing ideas…')
              : state.status == SimilarStatus.error
                  ? ErrorStateView(
                      message: state.error ?? 'Could not load similarity results',
                      onRetry: () => context.read<SimilarBloc>().add(const SimilarLoadRequested()),
                    )
                  : state.ideas.isEmpty
                      ? const EmptyStateView(
                          title: 'Not enough ideas yet',
                          message: 'Similarity needs at least one idea in the portfolio.',
                          icon: Icons.layers_outlined,
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F3FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE4E4FB)),
                              ),
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.link, size: 18, color: AppColors.think),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Similarity indications support human judgement. They must never automatically reject an idea — link, collaborate, merge or continue separately.',
                                      style: TextStyle(fontSize: 11.5, height: 1.55, color: Color(0xFF4C1D95)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Source idea', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.4)),
                                  const SizedBox(height: 7),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.line),
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.white,
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        value: state.sourceId,
                                        icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.muted),
                                        style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
                                        items: state.ideas
                                            .map((idea) => DropdownMenuItem<String>(
                                                  value: idea.id,
                                                  child: Text(
                                                    '${idea.id} · ${cleanTitle(idea['Idea Title']?.toString() ?? '')}',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontSize: 12),
                                                  ),
                                                ))
                                            .toList(),
                                        onChanged: (value) {
                                          if (value != null) {
                                            context.read<SimilarBloc>().add(SimilarSourceChanged(value));
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                  if (state.result != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      cleanTitle(state.result!.source['Idea Title']?.toString() ?? ''),
                                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.35),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      state.result!.source['Solution Summary']?.toString() ?? '',
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.5),
                                    ),
                                    const SizedBox(height: 8),
                                    TagWrap(
                                      values: stringList(state.result!.source['Technology']).take(4).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SectionHeading(
                              title: 'Matches (${state.result?.matches.length ?? 0})',
                              icon: Icons.search,
                            ),
                            if (state.busy)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
                              ),
                            ...?state.result?.matches.map((match) {
                              final title = cleanTitle(match.record['Idea Title']?.toString() ?? '');
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: AppCard(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: GestureDetector(
                                              onTap: () => pushRecord(context, widget.repository, 'ideas', match.record.id),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.35)),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${match.record.id} · ${match.record['Idea Owner'] ?? ''}',
                                                    style: const TextStyle(fontSize: 10, color: AppColors.muted),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            '${match.score}%',
                                            style: TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.w800,
                                              color: match.score >= 65 ? AppColors.think : AppColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      ProgressLine(
                                        fraction: match.score / 100,
                                        color: match.score >= 65 ? AppColors.think : AppColors.muted,
                                        height: 5,
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        'Shared concepts: ${match.common.isEmpty ? 'related portfolio context' : match.common.join(', ')}',
                                        style: const TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.4),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          OutlinedButton(
                                            onPressed: state.busy
                                                ? null
                                                : () => context.read<SimilarBloc>().add(
                                                      SimilarDecisionMade(
                                                        targetId: match.record.id,
                                                        decision: 'Link',
                                                        score: match.score,
                                                        reason: match.common.join(', '),
                                                      ),
                                                    ),
                                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10)),
                                            child: const Text('Link', style: TextStyle(fontSize: 10.5)),
                                          ),
                                          OutlinedButton(
                                            onPressed: state.busy
                                                ? null
                                                : () => context.read<SimilarBloc>().add(
                                                      SimilarDecisionMade(
                                                        targetId: match.record.id,
                                                        decision: 'Collaborate',
                                                        score: match.score,
                                                        reason: match.common.join(', '),
                                                      ),
                                                    ),
                                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10)),
                                            child: const Text('Collaborate', style: TextStyle(fontSize: 10.5)),
                                          ),
                                          TextButton(
                                            onPressed: state.busy
                                                ? null
                                                : () => context.read<SimilarBloc>().add(
                                                      SimilarDecisionMade(
                                                        targetId: match.record.id,
                                                        decision: 'Not related',
                                                        score: match.score,
                                                        reason: match.common.join(', '),
                                                      ),
                                                    ),
                                            style: TextButton.styleFrom(minimumSize: const Size(0, 32)),
                                            child: const Text('Not related', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            if ((state.result?.matches ?? []).isEmpty)
                              const AppCard(
                                child: Text(
                                  'No other ideas to compare yet.',
                                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              state.result?.notice ?? '',
                              style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1.5),
                            ),
                          ],
                        ),
        );
      },
    );
  }
}
