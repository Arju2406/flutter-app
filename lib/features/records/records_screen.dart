import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import 'record_form_screen.dart';
import 'records_bloc.dart';

class RecordsScreen extends StatelessWidget {
  final PlatformRepository repository;
  final String collection;
  final String title;
  final String? searchHint;
  final Map<String, String> initialFilters;

  const RecordsScreen({
    super.key,
    required this.repository,
    required this.collection,
    required this.title,
    this.searchHint,
    this.initialFilters = const {},
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordsBloc(repository, collection)
        ..add(RecordsLoadRequested(initialFilters: initialFilters)),
      child: _RecordsView(
        repository: repository,
        collection: collection,
        title: title,
        searchHint: searchHint,
      ),
    );
  }
}

class _RecordsView extends StatefulWidget {
  final PlatformRepository repository;
  final String collection;
  final String title;
  final String? searchHint;

  const _RecordsView({
    required this.repository,
    required this.collection,
    required this.title,
    this.searchHint,
  });

  @override
  State<_RecordsView> createState() => _RecordsViewState();
}

class _RecordsViewState extends State<_RecordsView> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 280) {
      context.read<RecordsBloc>().add(RecordsLoadMore());
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      context.read<RecordsBloc>().add(RecordsQueryChanged(value.trim()));
    });
  }

  List<String> _optionsFor(CollectionMeta meta, String fieldName, List<RecordModel> items) {
    final field = meta.fieldByName(fieldName);
    final options = <String>{...?field?.options};
    if (options.isEmpty) {
      for (final item in items) {
        final value = item[fieldName];
        if (value is List) {
          options.addAll(value.map((e) => e.toString()));
        } else if (value != null && value.toString().isNotEmpty) {
          options.add(value.toString());
        }
      }
    }
    final list = options.toList()..sort();
    return list;
  }

  Future<void> _pickFilter(CollectionMeta meta, RecordsState state, String fieldName) async {
    final options = _optionsFor(meta, fieldName, state.items);
    final current = state.filters[fieldName];
    final choice = await showChoiceSheet(
      context,
      title: fieldName,
      options: ['All', ...options],
      selected: current ?? 'All',
    );
    if (choice == null) return;
    context.read<RecordsBloc>().add(RecordsFilterChanged(fieldName, choice == 'All' ? null : choice));
  }

  Future<void> _create(CollectionMeta meta) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          repository: widget.repository,
          collection: widget.collection,
          meta: meta,
        ),
      ),
    );
    if (result == true && mounted) {
      context.read<RecordsBloc>().add(RecordsRefreshRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecordsBloc, RecordsState>(
      builder: (context, state) {
        final meta = state.meta;
        final title = meta?.label ?? widget.title;
        return PlatformScaffold(
          title: title,
          subtitle: meta != null ? '${meta.area} · ${state.total} records' : 'Loading module…',
          showBack: true,
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Sort',
              icon: const Icon(Icons.sort, size: 21),
              onSelected: (value) => context.read<RecordsBloc>().add(RecordsSortChanged(value)),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'updated', child: Text('Recently updated')),
                PopupMenuItem(value: 'created', child: Text('Newest created')),
                PopupMenuItem(value: 'title', child: Text('Title A–Z')),
                PopupMenuItem(value: 'status', child: Text('Status')),
              ],
            ),
          ],
          floatingActionButton: meta != null && !meta.readOnly
              ? FloatingActionButton.extended(
                  onPressed: () => _create(meta),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add, size: 20),
                  label: Text('New ${_shortLabel(meta.label)}'),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: _onQueryChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: widget.searchHint ?? 'Search ${title.toLowerCase()}…',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _search.clear();
                              context.read<RecordsBloc>().add(const RecordsQueryChanged(''));
                              setState(() {});
                            },
                          ),
                  ),
                ),
              ),
              if (meta != null && meta.filters.isNotEmpty)
                SizedBox(
                  height: 38,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          avatar: const Icon(Icons.filter_alt_outlined, size: 14),
                          label: Text(
                            state.filters.isEmpty ? 'All filters' : 'Clear filters',
                            style: const TextStyle(fontSize: 10.5),
                          ),
                          backgroundColor: state.filters.isEmpty ? const Color(0xFFF1F5F9) : const Color(0xFFEEF0FF),
                          onPressed: state.filters.isEmpty
                              ? null
                              : () {
                                  for (final key in state.filters.keys.toList()) {
                                    context.read<RecordsBloc>().add(RecordsFilterChanged(key, null));
                                  }
                                },
                        ),
                      ),
                      ...meta.filters.map((fieldName) {
                        final value = state.filters[fieldName];
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(
                              value == null ? fieldName : '$fieldName: $value',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: value == null ? FontWeight.w500 : FontWeight.w700,
                                color: value == null ? AppColors.inkSoft : AppColors.primaryDark,
                              ),
                            ),
                            backgroundColor: value == null ? const Color(0xFFF1F5F9) : const Color(0xFFEEF0FF),
                            onPressed: () => _pickFilter(meta, state, fieldName),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                child: Row(
                  children: [
                    Text(
                      '${state.total} ${state.total == 1 ? 'record' : 'records'}',
                      style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600),
                    ),
                    if (state.busy) ...[
                      const SizedBox(width: 8),
                      const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 1.5)),
                    ],
                    const Spacer(),
                    if (state.query.isNotEmpty)
                      Text('“${state.query}”', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                  ],
                ),
              ),
              Expanded(
                child: _buildBody(state, meta),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(RecordsState state, CollectionMeta? meta) {
    if (state.status == RecordsStatus.loading && state.items.isEmpty) {
      return const LoadingView(message: 'Loading records…');
    }
    if (state.status == RecordsStatus.error && state.items.isEmpty) {
      return ErrorStateView(
        message: state.error ?? 'Something went wrong',
        onRetry: () => context.read<RecordsBloc>().add(RecordsRefreshRequested()),
      );
    }
    if (meta == null) {
      return const LoadingView();
    }
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => context.read<RecordsBloc>().add(RecordsRefreshRequested()),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            EmptyStateView(
              title: 'Nothing here yet',
              message: state.query.isNotEmpty
                  ? 'No records match “${state.query}”. Try a broader search.'
                  : 'Create the first record and connect it to a validated problem, owner and measurable baseline.',
              icon: iconForModule(meta.icon),
              actionLabel: meta.readOnly ? null : 'Create ${_shortLabel(meta.label)}',
              onAction: meta.readOnly ? null : () => _create(meta),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => context.read<RecordsBloc>().add(RecordsRefreshRequested()),
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: state.loadingMore
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(
                        onPressed: () => context.read<RecordsBloc>().add(RecordsLoadMore()),
                        child: const Text('Load more'),
                      ),
              ),
            );
          }
          final record = state.items[index];
          return RecordTile(
            meta: meta,
            record: record,
            onTap: () => pushRecord(context, widget.repository, widget.collection, record.id),
          );
        },
      ),
    );
  }

  String _shortLabel(String label) {
    final lower = label.replaceAll('Case', '').trim().toLowerCase();
    return lower.isEmpty ? 'record' : lower;
  }
}
