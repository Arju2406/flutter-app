import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum SearchStatus { idle, loading, ready, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final Map<String, dynamic>? data;
  final String? error;

  const SearchState({required this.status, this.query = '', this.data, this.error});

  @override
  List<Object?> get props => [status, query, data, error];
}

abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchSubmitted extends SearchEvent {
  final String query;
  const SearchSubmitted(this.query);
  @override
  List<Object?> get props => [query];
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this.repository) : super(const SearchState(status: SearchStatus.idle)) {
    on<SearchSubmitted>((event, emit) async {
      final query = event.query.trim();
      if (query.isEmpty) {
        emit(const SearchState(status: SearchStatus.idle));
        return;
      }
      emit(SearchState(status: SearchStatus.loading, query: query));
      try {
        final data = await repository.search(query);
        emit(SearchState(status: SearchStatus.ready, query: query, data: data));
      } on ApiException catch (e) {
        emit(SearchState(status: SearchStatus.error, query: query, error: e.message));
      } catch (_) {
        emit(SearchState(status: SearchStatus.error, query: query, error: 'Search is unavailable right now.'));
      }
    });
  }

  final PlatformRepository repository;
}
