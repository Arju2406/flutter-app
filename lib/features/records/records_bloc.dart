import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum RecordsStatus { initial, loading, ready, error }

class RecordsState extends Equatable {
  final RecordsStatus status;
  final CollectionMeta? meta;
  final List<RecordModel> items;
  final int total;
  final String query;
  final Map<String, String> filters;
  final String sort;
  final String? error;
  final bool loadingMore;
  final bool busy;

  const RecordsState({
    required this.status,
    this.meta,
    this.items = const [],
    this.total = 0,
    this.query = '',
    this.filters = const {},
    this.sort = 'updated',
    this.error,
    this.loadingMore = false,
    this.busy = false,
  });

  bool get hasMore => items.length < total;

  RecordsState copyWith({
    RecordsStatus? status,
    CollectionMeta? meta,
    List<RecordModel>? items,
    int? total,
    String? query,
    Map<String, String>? filters,
    String? sort,
    String? error,
    bool? loadingMore,
    bool? busy,
  }) {
    return RecordsState(
      status: status ?? this.status,
      meta: meta ?? this.meta,
      items: items ?? this.items,
      total: total ?? this.total,
      query: query ?? this.query,
      filters: filters ?? this.filters,
      sort: sort ?? this.sort,
      error: error,
      loadingMore: loadingMore ?? this.loadingMore,
      busy: busy ?? this.busy,
    );
  }

  @override
  List<Object?> get props => [status, meta, items, total, query, filters, sort, error, loadingMore, busy];
}

abstract class RecordsEvent extends Equatable {
  const RecordsEvent();
  @override
  List<Object?> get props => [];
}

class RecordsLoadRequested extends RecordsEvent {
  final Map<String, String> initialFilters;
  const RecordsLoadRequested({this.initialFilters = const {}});
  @override
  List<Object?> get props => [initialFilters];
}

class RecordsRefreshRequested extends RecordsEvent {}

class RecordsQueryChanged extends RecordsEvent {
  final String query;
  const RecordsQueryChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class RecordsFilterChanged extends RecordsEvent {
  final String field;
  final String? value;
  const RecordsFilterChanged(this.field, this.value);
  @override
  List<Object?> get props => [field, value];
}

class RecordsSortChanged extends RecordsEvent {
  final String sort;
  const RecordsSortChanged(this.sort);
  @override
  List<Object?> get props => [sort];
}

class RecordsLoadMore extends RecordsEvent {}

class RecordsBloc extends Bloc<RecordsEvent, RecordsState> {
  RecordsBloc(this.repository, this.collection) : super(const RecordsState(status: RecordsStatus.initial)) {
    on<RecordsLoadRequested>(_onLoad);
    on<RecordsRefreshRequested>(_onLoad);
    on<RecordsQueryChanged>(_onQuery);
    on<RecordsFilterChanged>(_onFilter);
    on<RecordsSortChanged>(_onSort);
    on<RecordsLoadMore>(_onMore);
  }

  final PlatformRepository repository;
  final String collection;

  Future<void> _onLoad(RecordsEvent event, Emitter<RecordsState> emit) async {
    final filters = event is RecordsLoadRequested && state.items.isEmpty
        ? event.initialFilters
        : state.filters;
    if (state.items.isEmpty) {
      emit(state.copyWith(status: RecordsStatus.loading, error: null, filters: filters));
    } else {
      emit(state.copyWith(busy: true, error: null, filters: filters));
    }
    try {
      final meta = state.meta ?? await repository.collectionMeta(collection);
      final page = await repository.records(
        collection,
        q: state.query,
        filters: filters,
        sort: state.sort,
        limit: 30,
        offset: 0,
      );
      emit(RecordsState(
        status: RecordsStatus.ready,
        meta: meta,
        items: page.items,
        total: page.total,
        query: state.query,
        filters: filters,
        sort: state.sort,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(status: state.items.isEmpty ? RecordsStatus.error : RecordsStatus.ready, error: e.message, busy: false));
    } catch (_) {
      emit(state.copyWith(status: state.items.isEmpty ? RecordsStatus.error : RecordsStatus.ready, error: 'Could not load records.', busy: false));
    }
  }

  Future<void> _onQuery(RecordsQueryChanged event, Emitter<RecordsState> emit) async {
    emit(state.copyWith(query: event.query, busy: true, error: null));
    await _reload(emit);
  }

  Future<void> _onFilter(RecordsFilterChanged event, Emitter<RecordsState> emit) async {
    final filters = Map<String, String>.from(state.filters);
    if (event.value == null || event.value!.isEmpty) {
      filters.remove(event.field);
    } else {
      filters[event.field] = event.value!;
    }
    emit(state.copyWith(filters: filters, busy: true, error: null));
    await _reload(emit);
  }

  Future<void> _onSort(RecordsSortChanged event, Emitter<RecordsState> emit) async {
    emit(state.copyWith(sort: event.sort, busy: true, error: null));
    await _reload(emit);
  }

  Future<void> _reload(Emitter<RecordsState> emit) async {
    try {
      final page = await repository.records(
        collection,
        q: state.query,
        filters: state.filters,
        sort: state.sort,
        limit: 30,
        offset: 0,
      );
      emit(state.copyWith(
        status: RecordsStatus.ready,
        items: page.items,
        total: page.total,
        busy: false,
        error: null,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Could not load records.'));
    }
  }

  Future<void> _onMore(RecordsLoadMore event, Emitter<RecordsState> emit) async {
    if (state.loadingMore || !state.hasMore || state.status != RecordsStatus.ready) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await repository.records(
        collection,
        q: state.query,
        filters: state.filters,
        sort: state.sort,
        limit: 30,
        offset: state.items.length,
      );
      emit(state.copyWith(
        items: [...state.items, ...page.items],
        total: page.total,
        loadingMore: false,
      ));
    } catch (_) {
      emit(state.copyWith(loadingMore: false, error: 'Could not load more records.'));
    }
  }
}
