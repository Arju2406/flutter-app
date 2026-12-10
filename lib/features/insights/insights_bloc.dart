import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum InsightsStatus { loading, ready, error }

class InsightsState extends Equatable {
  final InsightsStatus status;
  final Map<String, dynamic>? data;
  final String? error;

  const InsightsState({required this.status, this.data, this.error});

  @override
  List<Object?> get props => [status, data, error];
}

abstract class InsightsEvent extends Equatable {
  const InsightsEvent();
  @override
  List<Object?> get props => [];
}

class InsightsLoadRequested extends InsightsEvent {}

class InsightsBloc extends Bloc<InsightsEvent, InsightsState> {
  InsightsBloc(this.repository) : super(const InsightsState(status: InsightsStatus.loading)) {
    on<InsightsLoadRequested>((event, emit) async {
      emit(const InsightsState(status: InsightsStatus.loading));
      try {
        final data = await repository.insights();
        emit(InsightsState(status: InsightsStatus.ready, data: data));
      } on ApiException catch (e) {
        emit(InsightsState(status: InsightsStatus.error, error: e.message));
      } catch (_) {
        emit(const InsightsState(status: InsightsStatus.error, error: 'Could not load portfolio insights.'));
      }
    });
  }

  final PlatformRepository repository;
}
