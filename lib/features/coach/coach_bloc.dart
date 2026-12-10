import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum CoachStatus { idle, loading, ready, error }

class CoachState extends Equatable {
  final CoachStatus status;
  final CoachResult? result;
  final Set<String> accepted;
  final Set<String> rejected;
  final String? error;
  final bool saving;
  final bool saved;

  const CoachState({
    required this.status,
    this.result,
    this.accepted = const {},
    this.rejected = const {},
    this.error,
    this.saving = false,
    this.saved = false,
  });

  CoachState copyWith({
    CoachStatus? status,
    CoachResult? result,
    Set<String>? accepted,
    Set<String>? rejected,
    String? error,
    bool? saving,
    bool? saved,
  }) {
    return CoachState(
      status: status ?? this.status,
      result: result ?? this.result,
      accepted: accepted ?? this.accepted,
      rejected: rejected ?? this.rejected,
      error: error,
      saving: saving ?? this.saving,
      saved: saved ?? this.saved,
    );
  }

  @override
  List<Object?> get props => [status, result, accepted, rejected, error, saving, saved];
}

abstract class CoachEvent extends Equatable {
  const CoachEvent();
  @override
  List<Object?> get props => [];
}

class CoachGenerate extends CoachEvent {
  final String input;
  const CoachGenerate(this.input);
  @override
  List<Object?> get props => [input];
}

class CoachAccept extends CoachEvent {
  final String key;
  const CoachAccept(this.key);
  @override
  List<Object?> get props => [key];
}

class CoachReject extends CoachEvent {
  final String key;
  const CoachReject(this.key);
  @override
  List<Object?> get props => [key];
}

class CoachAcceptAll extends CoachEvent {}

class CoachSaveSession extends CoachEvent {}

class CoachBloc extends Bloc<CoachEvent, CoachState> {
  CoachBloc(this.repository) : super(const CoachState(status: CoachStatus.idle)) {
    on<CoachGenerate>(_onGenerate);
    on<CoachAccept>(_onAccept);
    on<CoachReject>(_onReject);
    on<CoachAcceptAll>(_onAcceptAll);
    on<CoachSaveSession>(_onSave);
  }

  final PlatformRepository repository;

  Future<void> _onGenerate(CoachGenerate event, Emitter<CoachState> emit) async {
    if (event.input.trim().length < 30) {
      emit(state.copyWith(error: 'Describe the problem in at least 30 characters.'));
      return;
    }
    emit(CoachState(status: CoachStatus.loading));
    try {
      final result = await repository.coach(event.input.trim());
      emit(CoachState(status: CoachStatus.ready, result: result));
    } on ApiException catch (e) {
      emit(CoachState(status: CoachStatus.error, error: e.message));
    } catch (_) {
      emit(const CoachState(status: CoachStatus.error, error: 'The coach could not generate suggestions.'));
    }
  }

  void _onAccept(CoachAccept event, Emitter<CoachState> emit) {
    final accepted = {...state.accepted, event.key};
    final rejected = {...state.rejected}..remove(event.key);
    emit(state.copyWith(accepted: accepted, rejected: rejected));
  }

  void _onReject(CoachReject event, Emitter<CoachState> emit) {
    final rejected = {...state.rejected, event.key};
    final accepted = {...state.accepted}..remove(event.key);
    emit(state.copyWith(accepted: accepted, rejected: rejected));
  }

  void _onAcceptAll(CoachAcceptAll event, Emitter<CoachState> emit) {
    final result = state.result;
    if (result == null) return;
    emit(state.copyWith(
      accepted: result.suggestions.map((s) => s.key).toSet(),
      rejected: {},
    ));
  }

  Future<void> _onSave(CoachSaveSession event, Emitter<CoachState> emit) async {
    final result = state.result;
    if (result == null || state.saving) return;
    emit(state.copyWith(saving: true, error: null, saved: false));
    String text(String key) => result.textFor(key) ?? '';
    final acceptedCount = state.accepted.length;
    final rejectedCount = state.rejected.length;
    try {
      await repository.create('coachSessions', {
        'Coach Input': result.input,
        'Improved Problem Statement': text('problem'),
        'Recommended Title': text('title'),
        'Solution Approaches': text('approach'),
        'AI / Automation Opportunities': text('ai'),
        'Suggested Technologies': text('tech'),
        'Suggested KPIs': text('kpi'),
        'POC Hypothesis / Scope': text('poc'),
        'Risks / Dependencies': text('risk'),
        'Reuse Opportunities': text('reuse'),
        'User Decision': acceptedCount > 0 ? 'Accepted $acceptedCount of ${result.suggestions.length} suggestions' : 'Draft — pending review',
        'Generation Metadata': '${result.model} · $acceptedCount accepted, $rejectedCount rejected',
      });
      emit(state.copyWith(saving: false, saved: true));
    } on ApiException catch (e) {
      emit(state.copyWith(saving: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(saving: false, error: 'Could not save the coaching session.'));
    }
  }
}
