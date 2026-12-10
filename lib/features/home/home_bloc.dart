import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum HomeStatus { initial, loading, ready, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final Map<String, dynamic>? data;
  final String? error;

  const HomeState({required this.status, this.data, this.error});

  HomeState copyWith({HomeStatus? status, Map<String, dynamic>? data, String? error}) =>
      HomeState(status: status ?? this.status, data: data ?? this.data, error: error);

  @override
  List<Object?> get props => [status, data, error];
}

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class HomeLoadRequested extends HomeEvent {}

class HomeRefreshRequested extends HomeEvent {}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this.repository) : super(const HomeState(status: HomeStatus.initial)) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeRefreshRequested>(_onLoad);
  }

  final PlatformRepository repository;

  Future<void> _onLoad(HomeEvent event, Emitter<HomeState> emit) async {
    if (state.data == null) {
      emit(state.copyWith(status: HomeStatus.loading, error: null));
    }
    try {
      final data = await repository.home();
      emit(HomeState(status: HomeStatus.ready, data: data));
    } on ApiException catch (e) {
      emit(HomeState(status: HomeStatus.error, data: state.data, error: e.message));
    } catch (_) {
      emit(HomeState(status: HomeStatus.error, data: state.data, error: 'Could not load the dashboard.'));
    }
  }
}
