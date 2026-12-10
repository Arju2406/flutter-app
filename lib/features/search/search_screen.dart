import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_widgets.dart';
import 'search_bloc.dart';

class SearchScreen extends StatelessWidget {
  final PlatformRepository repository;
  final String? initialQuery;

  const SearchScreen({super.key, required this.repository, this.initialQuery});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(repository)
        ..add(SearchSubmitted(initialQuery ?? '')),
      child: _SearchView(repository: repository, initialQuery: initialQuery),
    );
  }
}

class _SearchView extends StatefulWidget {
  final PlatformRepository repository;
  final String? initialQuery;

  const _SearchView({required this.repository, this.initialQuery});

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  late final TextEditingController _controller;

  static const _suggestions = [
    'Which benefits are validated?',
    'KYC onboarding',
    'SOC alert fatigue',
    'reusable accelerators',
    'POCs at risk',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    if ((widget.initialQuery ?? '').isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<SearchBloc>().add(SearchSubmitted(widget.initialQuery!));
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit([String? value]) {
    FocusScope.of(context).unfocus();
    final query = (value ?? _controller.text).trim();
    if (query.isEmpty) return;
    _controller.text = query;
    context.read<SearchBloc>().add(SearchSubmitted(query));
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        final groups = (state.data?['groups'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        final answer = state.data?['answer']?.toString() ?? '';
        final grounding = (state.data?['grounding'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const Text('Search & Ask'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: (widget.initialQuery ?? '').isEmpty,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _submit,
                        decoration: const InputDecoration(
                          hintText: 'Ask a question or search the portfolio…',
                          prefixIcon: Icon(Icons.search, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: FilledButton(
                        onPressed: state.status == SearchStatus.loading ? null : () => _submit(),
                        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                        child: state.status == SearchStatus.loading
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.arrow_forward, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.status != SearchStatus.idle)
                Expanded(
                  child: state.status == SearchStatus.loading
                      ? const LoadingView(message: 'Searching grounded records…')
                      : state.status == SearchStatus.error
                          ? ErrorStateView(
                              message: state.error ?? 'Search failed',
                              onRetry: () => _submit(state.query),
                            )
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                              children: [
                                AppCard(
                                  color: const Color(0xFFF8F7FF),
                                  borderColor: const Color(0xFFE4E4FB),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.auto_awesome, size: 15, color: AppColors.think),
                                          const SizedBox(width: 6),
                                          const Text('Grounded answer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(5)),
                                            child: const Text('AI SYNTHESIS', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: AppColors.think)),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        answer,
                                        style: const TextStyle(fontSize: 12.5, height: 1.6, color: AppColors.inkSoft),
                                      ),
                                      if (grounding.isNotEmpty) ...[
                                        const SizedBox(height: 9),
                                        Wrap(
                                          spacing: 5,
                                          runSpacing: 5,
                                          children: grounding.take(4).map((g) {
                                            return ActionChip(
                                              label: Text(
                                                '${g['label']} · ${g['id']}',
                                                style: const TextStyle(fontSize: 9.5),
                                              ),
                                              onPressed: () => pushRecord(
                                                context,
                                                repo,
                                                g['collection']?.toString() ?? 'problems',
                                                g['id'].toString(),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                if (groups.isEmpty)
                                  const EmptyStateView(
                                    title: 'No grounded results',
                                    message: 'Try another keyword or a broader portfolio question.',
                                    icon: Icons.search_off,
                                  )
                                else
                                  ...groups.map(
                                    (group) => Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: AppCard(
                                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  group['label']?.toString() ?? '',
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '${(group['items'] as List? ?? []).length}',
                                                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            ...(group['items'] as List? ?? []).whereType<Map>().map((raw) {
                                              final record = Map<String, dynamic>.from(raw['record'] as Map? ?? {});
                                              return InkWell(
                                                onTap: () => pushRecord(
                                                  context,
                                                  repo,
                                                  group['key']?.toString() ?? 'problems',
                                                  record['id'].toString(),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              cleanTitle(
                                                                record['_display_title']?.toString() ??
                                                                    record['Problem Title']?.toString() ??
                                                                    record['Idea Title']?.toString() ??
                                                                    record['id']?.toString() ??
                                                                    '',
                                                              ),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                                            ),
                                                            Text(
                                                              record['id']?.toString() ?? '',
                                                              style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Answers link back to source records and evidence. Estimated and validated outcomes remain distinct.',
                                  style: TextStyle(fontSize: 10, color: AppColors.muted, height: 1.5),
                                ),
                              ],
                            ),
                )
              else
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                    children: [
                      const Text(
                        'Ask across problems, ideas, POCs, evidence and validated outcomes.',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _suggestions
                            .map(
                              (q) => ActionChip(
                                label: Text(q, style: const TextStyle(fontSize: 10.5)),
                                onPressed: () => _submit(q),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      const AppCard(
                        child: Column(
                          children: [
                            Icon(Icons.verified_outlined, size: 30, color: AppColors.primary),
                            SizedBox(height: 8),
                            Text('Grounded, not guessed', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            SizedBox(height: 4),
                            Text(
                              'Results come from the portfolio record of truth. Every answer shows its grounding links so you can inspect the source.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
