import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum DetailStatus { initial, loading, ready, error }

class DetailState extends Equatable {
  final DetailStatus status;
  final CollectionMeta? meta;
  final RecordModel? record;
  final List<Map<String, dynamic>> related;
  final List<Map<String, dynamic>> history;
  final List<Map<String, dynamic>> audit;
  final String? error;
  final bool busy;

  const DetailState({
    required this.status,
    this.meta,
    this.record,
    this.related = const [],
    this.history = const [],
    this.audit = const [],
    this.error,
    this.busy = false,
  });

  DetailState copyWith({
    DetailStatus? status,
    CollectionMeta? meta,
    RecordModel? record,
    List<Map<String, dynamic>>? related,
    List<Map<String, dynamic>>? history,
    List<Map<String, dynamic>>? audit,
    String? error,
    bool? busy,
  }) {
    return DetailState(
      status: status ?? this.status,
      meta: meta ?? this.meta,
      record: record ?? this.record,
      related: related ?? this.related,
      history: history ?? this.history,
      audit: audit ?? this.audit,
      error: error,
      busy: busy ?? this.busy,
    );
  }

  @override
  List<Object?> get props => [status, meta, record, related, history, audit, error, busy];
}

abstract class DetailEvent extends Equatable {
  const DetailEvent();
  @override
  List<Object?> get props => [];
}

class DetailLoadRequested extends DetailEvent {}

class DetailRefreshRequested extends DetailEvent {}

class DetailStageChanged extends DetailEvent {
  final String stage;
  const DetailStageChanged(this.stage);
  @override
  List<Object?> get props => [stage];
}

class DetailCommentAdded extends DetailEvent {
  final String text;
  const DetailCommentAdded(this.text);
  @override
  List<Object?> get props => [text];
}

class RecordDetailBloc extends Bloc<DetailEvent, DetailState> {
  RecordDetailBloc(this.repository, this.collection, this.recordId)
      : super(const DetailState(status: DetailStatus.initial)) {
    on<DetailLoadRequested>(_onLoad);
    on<DetailRefreshRequested>(_onLoad);
    on<DetailStageChanged>(_onStage);
    on<DetailCommentAdded>(_onComment);
  }

  final PlatformRepository repository;
  final String collection;
  final String recordId;

  Future<void> _onLoad(DetailEvent event, Emitter<DetailState> emit) async {
    if (state.record == null) {
      emit(state.copyWith(status: DetailStatus.loading, error: null));
    } else {
      emit(state.copyWith(busy: true, error: null));
    }
    try {
      final meta = state.meta ?? await repository.collectionMeta(collection);
      final results = await Future.wait([
        repository.record(collection, recordId),
        repository.related(collection, recordId),
        repository.activity(collection, recordId),
      ]);
      final record = results[0] as RecordModel;
      final related = results[1] as List<Map<String, dynamic>>;
      final activity = results[2] as Map<String, dynamic>;
      emit(DetailState(
        status: DetailStatus.ready,
        meta: meta,
        record: record,
        related: related,
        history: (activity['history'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
        audit: (activity['audit'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(status: state.record == null ? DetailStatus.error : DetailStatus.ready, error: e.message, busy: false));
    } catch (_) {
      emit(state.copyWith(status: state.record == null ? DetailStatus.error : DetailStatus.ready, error: 'Could not load record.', busy: false));
    }
  }

  Future<void> _onStage(DetailStageChanged event, Emitter<DetailState> emit) async {
    emit(state.copyWith(busy: true, error: null));
    try {
      final updated = await repository.transition(collection, recordId, event.stage);
      final activity = await repository.activity(collection, recordId);
      emit(state.copyWith(
        record: updated,
        history: (activity['history'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
        audit: (activity['audit'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
        busy: false,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Could not change the stage.'));
    }
  }

  Future<void> _onComment(DetailCommentAdded event, Emitter<DetailState> emit) async {
    emit(state.copyWith(busy: true, error: null));
    try {
      await repository.comment(collection, recordId, event.text);
      final updated = await repository.record(collection, recordId);
      emit(state.copyWith(record: updated, busy: false));
    } on ApiException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Could not add the comment.'));
    }
  }
}
