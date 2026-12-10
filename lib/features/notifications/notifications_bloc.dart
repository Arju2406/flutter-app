import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum NotificationsStatus { loading, ready, error }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<RecordModel> items;
  final int unread;
  final String? error;
  final bool busy;

  const NotificationsState({
    required this.status,
    this.items = const [],
    this.unread = 0,
    this.error,
    this.busy = false,
  });

  @override
  List<Object?> get props => [status, items, unread, error, busy];
}

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsLoadRequested extends NotificationsEvent {}

class NotificationsMarkRead extends NotificationsEvent {
  final String id;
  const NotificationsMarkRead(this.id);
  @override
  List<Object?> get props => [id];
}

class NotificationsMarkAllRead extends NotificationsEvent {}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(this.repository) : super(const NotificationsState(status: NotificationsStatus.loading)) {
    on<NotificationsLoadRequested>(_onLoad);
    on<NotificationsMarkRead>((event, emit) async {
      emit(NotificationsState(status: state.status, items: state.items, unread: state.unread, busy: true));
      try {
        await repository.markNotificationRead(event.id);
      } catch (_) {
        // Reload to surface the authoritative state.
      }
      add(NotificationsLoadRequested());
    });
    on<NotificationsMarkAllRead>((event, emit) async {
      emit(NotificationsState(status: state.status, items: state.items, unread: state.unread, busy: true));
      try {
        await repository.markAllNotificationsRead();
      } catch (_) {}
      add(NotificationsLoadRequested());
    });
  }

  final PlatformRepository repository;

  Future<void> _onLoad(NotificationsEvent event, Emitter<NotificationsState> emit) async {
    if (state.items.isEmpty) {
      emit(const NotificationsState(status: NotificationsStatus.loading));
    }
    try {
      final data = await repository.notifications();
      final items = (data['items'] as List? ?? [])
          .whereType<Map>()
          .map((e) => RecordModel.fromJson('notifications', Map<String, dynamic>.from(e)))
          .toList();
      emit(NotificationsState(
        status: NotificationsStatus.ready,
        items: items,
        unread: int.tryParse(data['unread']?.toString() ?? '') ?? 0,
      ));
    } on ApiException catch (e) {
      emit(NotificationsState(status: NotificationsStatus.error, error: e.message, items: state.items));
    } catch (_) {
      emit(NotificationsState(status: NotificationsStatus.error, error: 'Could not load notifications.', items: state.items));
    }
  }
}
