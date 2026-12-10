import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum WorkspaceStatus { loading, ready, error }

class WorkspaceState extends Equatable {
  final WorkspaceStatus status;
  final Map<String, dynamic>? data;
  final String? error;

  const WorkspaceState({required this.status, this.data, this.error});

  @override
  List<Object?> get props => [status, data, error];
}

abstract class WorkspaceEvent extends Equatable {
  const WorkspaceEvent();
  @override
  List<Object?> get props => [];
}

class WorkspaceLoadRequested extends WorkspaceEvent {}

class WorkspaceBloc extends Bloc<WorkspaceEvent, WorkspaceState> {
  WorkspaceBloc(this.repository) : super(const WorkspaceState(status: WorkspaceStatus.loading)) {
    on<WorkspaceLoadRequested>((event, emit) async {
      emit(const WorkspaceState(status: WorkspaceStatus.loading));
      try {
        final data = await repository.workspace();
        emit(WorkspaceState(status: WorkspaceStatus.ready, data: data));
      } on ApiException catch (e) {
        emit(WorkspaceState(status: WorkspaceStatus.error, error: e.message));
      } catch (_) {
        emit(const WorkspaceState(status: WorkspaceStatus.error, error: 'Could not load your workspace.'));
      }
    });
  }

  final PlatformRepository repository;
}
