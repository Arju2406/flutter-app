import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_widgets.dart';
import 'notifications_bloc.dart';

class NotificationsScreen extends StatelessWidget {
  final PlatformRepository repository;

  const NotificationsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsBloc(repository)..add(NotificationsLoadRequested()),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  String _filter = 'All';

  bool _isUnread(RecordModel n) => (n['Created / Read / Expiry']?.toString() ?? '').contains('Unread');

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PlatformRepository>();
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        final items = state.items.where((n) {
          if (_filter == 'Unread') return _isUnread(n);
          if (_filter == 'Action required') return n['Action Required'] == true;
          return true;
        }).toList();
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notifications'),
                Text(
                  '${state.unread} unread',
                  style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: state.unread == 0
                    ? null
                    : () => context.read<NotificationsBloc>().add(NotificationsMarkAllRead()),
                child: const Text('Mark all read', style: TextStyle(fontSize: 11)),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: state.status == NotificationsStatus.loading
              ? const LoadingView(message: 'Loading notifications…')
              : state.status == NotificationsStatus.error
                  ? ErrorStateView(
                      message: state.error ?? 'Could not load notifications',
                      onRetry: () => context.read<NotificationsBloc>().add(NotificationsLoadRequested()),
                    )
                  : Column(
                      children: [
                        SizedBox(
                          height: 42,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            children: ['All', 'Unread', 'Action required']
                                .map(
                                  (filter) => Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ChoiceChip(
                                      label: Text(filter, style: const TextStyle(fontSize: 10.5)),
                                      selected: _filter == filter,
                                      onSelected: (_) => setState(() => _filter = filter),
                                      selectedColor: const Color(0xFFEEF0FF),
                                      labelStyle: TextStyle(
                                        color: _filter == filter ? AppColors.primaryDark : AppColors.inkSoft,
                                        fontWeight: _filter == filter ? FontWeight.w700 : FontWeight.w500,
                                      ),
                                      showCheckmark: false,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        Expanded(
                          child: items.isEmpty
                              ? const EmptyStateView(
                                  title: 'You are all caught up',
                                  message: 'No notifications match this filter.',
                                  icon: Icons.notifications_none,
                                )
                              : RefreshIndicator(
                                  onRefresh: () async => context.read<NotificationsBloc>().add(NotificationsLoadRequested()),
                                  child: ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                                    itemCount: items.length,
                                    itemBuilder: (context, index) {
                                      final n = items[index];
                                      final unread = _isUnread(n);
                                      final action = n['Action Required'] == true;
                                      final related = n['Related Object / Action Link']?.toString() ?? '';
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: AppCard(
                                          padding: const EdgeInsets.all(13),
                                          color: unread ? Colors.white : const Color(0xFFFBFCFE),
                                          borderColor: unread ? const Color(0xFFC7D2FE) : AppColors.line,
                                          onTap: () {
                                            if (unread) {
                                              context.read<NotificationsBloc>().add(NotificationsMarkRead(n.id));
                                            }
                                            if (RegExp(r'[A-Z]{2,4}-\d+').hasMatch(related)) {
                                              pushRecordRef(context, repo, related);
                                            }
                                          },
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: BoxDecoration(
                                                  color: (action ? AppColors.danger : unread ? AppColors.discover : AppColors.muted).withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(9),
                                                ),
                                                child: Icon(
                                                  action ? Icons.priority_high_rounded : Icons.notifications_none,
                                                  size: 16,
                                                  color: action ? AppColors.danger : unread ? AppColors.discover : AppColors.muted,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      n['Title / Message']?.toString() ?? '',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        height: 1.4,
                                                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      related,
                                                      style: const TextStyle(fontSize: 10, color: AppColors.muted),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      n['Created / Read / Expiry']?.toString() ?? '',
                                                      style: const TextStyle(fontSize: 9, color: AppColors.muted),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (unread)
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  margin: const EdgeInsets.only(top: 3),
                                                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}
