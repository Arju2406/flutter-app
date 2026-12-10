import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum SimilarStatus { initial, loading, ready, error }

class SimilarState extends Equatable {
  final SimilarStatus status;
  final List<RecordModel> ideas;
  final String? sourceId;
  final SimilarResult? result;
  final String? error;
  final bool busy;
  final String? lastDecision;

  const SimilarState({
    required this.status,
    this.ideas = const [],
    this.sourceId,
    this.result,
    this.error,
    this.busy = false,
    this.lastDecision,
  });

  SimilarState copyWith({
    SimilarStatus? status,
    List<RecordModel>? ideas,
    String? sourceId,
    SimilarResult? result,
    String? error,
    bool? busy,
    String? lastDecision,
  }) {
    return SimilarState(
      status: status ?? this.status,
      ideas: ideas ?? this.ideas,
      sourceId: sourceId ?? this.sourceId,
      result: result ?? this.result,
      error: error,
      busy: busy ?? this.busy,
      lastDecision: lastDecision,
    );
  }

  @override
  List<Object?> get props => [status, ideas, sourceId, result, error, busy, lastDecision];
}

abstract class SimilarEvent extends Equatable {
  const SimilarEvent();
  @override
  List<Object?> get props => [];
}

class SimilarLoadRequested extends SimilarEvent {
  final String? initialSourceId;
  const SimilarLoadRequested({this.initialSourceId});
  @override
  List<Object?> get props => [initialSourceId];
}

class SimilarSourceChanged extends SimilarEvent {
  final String ideaId;
  const SimilarSourceChanged(this.ideaId);
  @override
  List<Object?> get props => [ideaId];
}

class SimilarDecisionMade extends SimilarEvent {
  final String targetId;
  final String decision;
  final int score;
  final String reason;
  const SimilarDecisionMade({
    required this.targetId,
    required this.decision,
    required this.score,
    required this.reason,
  });
  @override
  List<Object?> get props => [targetId, decision, score];
}

class SimilarBloc extends Bloc<SimilarEvent, SimilarState> {
  SimilarBloc(this.repository) : super(const SimilarState(status: SimilarStatus.initial)) {
    on<SimilarLoadRequested>(_onLoad);
    on<SimilarSourceChanged>(_onSource);
    on<SimilarDecisionMade>(_onDecision);
  }

  final PlatformRepository repository;

  Future<void> _onLoad(SimilarLoadRequested event, Emitter<SimilarState> emit) async {
    emit(state.copyWith(status: SimilarStatus.loading, error: null));
    try {
      final page = await repository.records('ideas', limit: 100, sort: 'updated');
      final sourceId = event.initialSourceId ?? (page.items.isNotEmpty ? page.items.first.id : null);
      if (sourceId == null) {
        emit(state.copyWith(status: SimilarStatus.ready, ideas: page.items, sourceId: null, result: null));
        return;
      }
      final result = await repository.similar(sourceId);
      emit(SimilarState(status: SimilarStatus.ready, ideas: page.items, sourceId: sourceId, result: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: SimilarStatus.error, error: e.message));
    } catch (_) {
      emit(state.copyWith(status: SimilarStatus.error, error: 'Could not load similarity results.'));
    }
  }

  Future<void> _onSource(SimilarSourceChanged event, Emitter<SimilarState> emit) async {
    emit(state.copyWith(sourceId: event.ideaId, busy: true, error: null));
    try {
      final result = await repository.similar(event.ideaId);
      emit(state.copyWith(result: result, busy: false, status: SimilarStatus.ready));
    } on ApiException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Could not compare these ideas.'));
    }
  }

  Future<void> _onDecision(SimilarDecisionMade event, Emitter<SimilarState> emit) async {
    final source = state.sourceId;
    if (source == null) return;
    emit(state.copyWith(busy: true, error: null, lastDecision: null));
    try {
      await repository.similarityDecision(
        source,
        targetId: event.targetId,
        decision: event.decision,
        score: event.score,
        reason: event.reason,
      );
      emit(state.copyWith(busy: false, lastDecision: event.decision));
    } on ApiException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Could not record the decision.'));
    }
  }
}
