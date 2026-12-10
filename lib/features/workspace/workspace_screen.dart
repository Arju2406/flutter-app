import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/auth_bloc.dart';
import '../notifications/notifications_screen.dart';
import 'workspace_bloc.dart';

class WorkspaceScreen extends StatelessWidget {
  final PlatformRepository repository;

  const WorkspaceScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkspaceBloc(repository)..add(WorkspaceLoadRequested()),
      child: _WorkspaceView(repository: repository),
    );
  }
}

class _WorkspaceView extends StatelessWidget {
  final PlatformRepository repository;

  const _WorkspaceView({required this.repository});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    return BlocBuilder<WorkspaceBloc, WorkspaceState>(
      builder: (context, state) {
        return PlatformScaffold(
          title: 'My Workspace',
          subtitle: 'Your actions, ideas and proof',
          showBack: true,
          body: state.status == WorkspaceStatus.loading
              ? const LoadingView(message: 'Loading your workspace…')
              : state.status == WorkspaceStatus.error
                  ? ErrorStateView(
                      message: state.error ?? 'Could not load workspace',
                      onRetry: () => context.read<WorkspaceBloc>().add(WorkspaceLoadRequested()),
                    )
                  : _Content(data: state.data ?? {}, user: user),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  final Map<String, dynamic> data;
  final dynamic user;

  const _Content({required this.data, required this.user});

  @override
  Widget build(BuildContext context) {
    final counts = Map<String, dynamic>.from(data['counts'] ?? {});
    final actions = (data['actions'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final ideas = (data['my_ideas'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final pocs = (data['my_pocs'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final reviews = (data['my_reviews'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final repo = context.read<PlatformRepository>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
      children: [
        AppCard(
          child: Row(
            children: [
              AvatarCircle(name: user?.name?.toString() ?? 'User', size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name?.toString() ?? 'User', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      '${user?.designation ?? ''} · ${user?.businessUnit ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: (user?.roles as List? ?? [])
                          .take(2)
                          .map((role) => StatusChip(text: role.toString(), small: true))
                          .toList(),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${counts['contributions'] ?? 0}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const Text('contributions', style: TextStyle(fontSize: 9, color: AppColors.muted)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: KpiTile(label: 'My ideas', value: '${counts['ideas'] ?? 0}', foot: 'owned', icon: Icons.lightbulb_outline, accent: AppColors.think)),
            const SizedBox(width: 10),
            Expanded(child: KpiTile(label: 'My POCs', value: '${counts['pocs'] ?? 0}', foot: 'active', icon: Icons.rocket_launch_outlined, accent: AppColors.conquer)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: KpiTile(label: 'My reviews', value: '${counts['reviews'] ?? 0}', foot: 'assigned', icon: Icons.groups_outlined, accent: AppColors.challenge)),
            const SizedBox(width: 10),
            Expanded(child: KpiTile(label: 'Unread', value: '${counts['notifications'] ?? 0}', foot: 'notifications', icon: Icons.notifications_none, accent: AppColors.primary)),
          ],
        ),
        const SizedBox(height: 18),
        SectionHeading(
          title: 'My actions (${actions.length})',
          icon: Icons.check_circle_outline,
          actionLabel: 'All notifications',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => NotificationsScreen(repository: repo)),
          ),
        ),
        if (actions.isEmpty)
          const AppCard(child: Text('No action-required notifications. You are all caught up.', style: TextStyle(fontSize: 12, color: AppColors.muted)))
        else
          ...actions.map(
            (action) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.priority_high_rounded, size: 17, color: AppColors.danger),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            action['Title / Message']?.toString() ?? '',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            action['Related Object / Action Link']?.toString() ?? '',
                            style: const TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        SectionHeading(title: 'My ideas', icon: Icons.lightbulb_outline, actionLabel: 'Explore', onAction: () => pushCollection(context, repo, collection: 'ideas', title: 'Explore Ideas')),
        if (ideas.isEmpty)
          const AppCard(child: Text('No ideas owned yet. Capture a problem and develop a structured solution.', style: TextStyle(fontSize: 12, color: AppColors.muted)))
        else
          ...ideas.take(6).map(
            (idea) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                onTap: () => pushRecord(context, repo, 'ideas', idea['id'].toString()),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cleanTitle(idea['_display_title']?.toString() ?? idea['Idea Title']?.toString() ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${idea['Solution Type'] ?? ''} · ${idea['Expected Hours Saved'] ?? 0} h/mo',
                            style: const TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(text: idea['Board Stage']?.toString(), small: true),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        SectionHeading(title: 'My POCs', icon: Icons.rocket_launch_outlined, actionLabel: 'Workspace', onAction: () => pushCollection(context, repo, collection: 'pocs', title: 'POC Workspace')),
        if (pocs.isEmpty)
          const AppCard(child: Text('No POCs assigned to you.', style: TextStyle(fontSize: 12, color: AppColors.muted)))
        else
          ...pocs.take(5).map(
            (poc) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                onTap: () => pushRecord(context, repo, 'pocs', poc['id'].toString()),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cleanTitle(poc['_display_title']?.toString() ?? poc['POC ID / Title']?.toString() ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${poc['Status'] ?? ''} · ${(poc['Progress'] as num?)?.toInt() ?? 0}% complete',
                            style: const TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(text: poc['Health']?.toString(), small: true),
                  ],
                ),
              ),
            ),
          ),
        if (reviews.isNotEmpty) ...[
          const SizedBox(height: 10),
          SectionHeading(title: 'My reviews', icon: Icons.groups_outlined, actionLabel: '${reviews.length}', onAction: () {}),
          ...reviews.take(4).map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                onTap: () => pushRecord(context, repo, 'evaluations', review['id'].toString()),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        cleanTitle(review['_display_title']?.toString() ?? ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    StatusChip(text: review['Decision']?.toString(), small: true),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        const AppCard(
          color: Color(0xFFF5F3FF),
          borderColor: Color(0xFFE4E4FB),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.workspace_premium_outlined, size: 18, color: AppColors.think),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Achievements are transparent and action-based: capturing problems, validating benefits, publishing stories and packaging reusable assets.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF4C1D95), height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
