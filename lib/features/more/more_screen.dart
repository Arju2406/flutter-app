import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/navigation.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/auth_bloc.dart';
import '../records/record_form_screen.dart';
import '../records/records_screen.dart';

class MoreScreen extends StatefulWidget {
  final PlatformRepository repository;

  const MoreScreen({super.key, required this.repository});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  List<ModuleScreen>? _screens;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final screens = await widget.repository.screens();
      if (!mounted) return;
      setState(() => _screens = screens);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    }
  }

  void _open(ModuleScreen screen) {
    switch (screen.slug) {
      case 'ai-coach':
        pushCoach(context, widget.repository);
        return;
      case 'similar-ideas':
        pushSimilar(context, widget.repository);
        return;
      case 'search':
        pushSearch(context, widget.repository);
        return;
      case 'insights':
        pushInsights(context, widget.repository);
        return;
      case 'workspace':
        pushWorkspace(context, widget.repository);
        return;
      case 'notifications':
        pushNotifications(context, widget.repository);
        return;
      case 'profile':
        pushProfile(context, widget.repository);
        return;
      case 'challenge':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RecordsScreen(
              repository: widget.repository,
              collection: 'ideas',
              title: 'Challenge Board',
              initialFilters: const {'Board Stage': 'Under Challenge'},
            ),
          ),
        );
        return;
      case 'registers':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RecordsScreen(
              repository: widget.repository,
              collection: 'risks',
              title: 'Risk & Decisions',
            ),
          ),
        );
        return;
      case 'submit-problem':
        _newProblem();
        return;
    }
    if (screen.collection != null) {
      pushCollection(
        context,
        widget.repository,
        collection: screen.collection!,
        title: screen.label,
      );
    }
  }

  Future<void> _newProblem() async {
    try {
      final meta = await widget.repository.collectionMeta('problems');
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RecordFormScreen(
            repository: widget.repository,
            collection: 'problems',
            meta: meta,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, 'Could not open the form: $e', error: true);
    }
  }

  Future<void> _changeServer() async {
    final controller = TextEditingController(text: widget.repository.baseUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('API server URL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(hintText: 'https://your-tunnel.trycloudflare.com'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use the URL printed by backend/tunnel.ps1. If the tunnel restarts, update the URL and sign in again.',
              style: TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      widget.repository.setBaseUrl(result);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('tl_base_url', widget.repository.baseUrl);
      if (!mounted) return;
      showAppSnackBar(context, 'Server URL updated');
      setState(() {});
    }
  }

  Future<void> _resetDemo() async {
    final ok = await confirmAction(
      context,
      title: 'Reset demo data?',
      message: 'The original seeded portfolio will be restored. Changes made in this environment will be lost.',
      confirmLabel: 'Reset data',
      danger: true,
    );
    if (!ok) return;
    try {
      await widget.repository.resetDemo();
      if (!mounted) return;
      showAppSnackBar(context, 'Demo data restored. Please sign in again.');
      context.read<AuthBloc>().add(AuthLogoutRequested());
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, 'Reset failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final screens = _screens ?? [];
    final areas = <String>['Discover', 'Think', 'Challenge', 'Conquer', 'Amplify', 'Insights', 'Experience', 'Administration', 'Knowledge'];
    return PlatformScaffold(
      title: 'More',
      subtitle: 'All modules, admin & settings',
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
          children: [
            AppCard(
              onTap: () => pushProfile(context, widget.repository),
              child: Row(
                children: [
                  AvatarCircle(name: user?.name ?? 'User', size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? 'User', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(
                          '${user?.designation ?? ''} · ${user?.businessUnit ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SectionHeading(title: 'Quick actions', icon: Icons.bolt_outlined),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.45,
              children: [
                _quickAction(Icons.auto_awesome, 'AI Idea Coach', AppColors.think, () => pushCoach(context, widget.repository)),
                _quickAction(Icons.layers_outlined, 'Similar Ideas', AppColors.primary, () => pushSimilar(context, widget.repository)),
                _quickAction(Icons.search, 'Search & Ask', AppColors.insights, () => pushSearch(context, widget.repository)),
                _quickAction(Icons.insert_chart_outlined, 'Insights', AppColors.insights, () => pushInsights(context, widget.repository)),
                _quickAction(Icons.person_outline, 'My Workspace', AppColors.challenge, () => pushWorkspace(context, widget.repository)),
                _quickAction(Icons.notifications_none, 'Notifications', AppColors.discover, () => pushNotifications(context, widget.repository)),
              ],
            ),
            const SizedBox(height: 18),
            if (_error != null)
              ErrorStateView(message: _error!, onRetry: _load)
            else if (screens.isEmpty)
              const LoadingView(message: 'Loading modules…')
            else
              ...areas.map((area) {
                final items = screens.where((s) => s.area == area && s.slug != 'home').toList();
                if (items.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeading(
                      title: area,
                      icon: iconForModule(items.first.icon),
                    ),
                    AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      child: Column(
                        children: items.map((screen) {
                          final isLast = screen == items.last;
                          return Column(
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                leading: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: areaColor(area).withOpacity(0.09),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(iconForModule(screen.icon), size: 15, color: areaColor(area)),
                                ),
                                title: Text(screen.label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                                subtitle: screen.collection == null
                                    ? null
                                    : Text(
                                        '${screen.recordCount} records',
                                        style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                                      ),
                                trailing: const Icon(Icons.chevron_right, size: 17, color: AppColors.muted),
                                onTap: () => _open(screen),
                              ),
                              if (!isLast) const Divider(height: 1),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                );
              }),
            const SectionHeading(title: 'Settings', icon: Icons.settings_outlined),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.dns_outlined, size: 19, color: AppColors.muted),
                    title: const Text('API server', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      widget.repository.baseUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 17, color: AppColors.muted),
                    onTap: _changeServer,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.refresh, size: 19, color: AppColors.muted),
                    title: const Text('Reset demo data', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Restore the seeded portfolio', style: TextStyle(fontSize: 9.5, color: AppColors.muted)),
                    onTap: _resetDemo,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.logout, size: 19, color: AppColors.danger),
                    title: const Text('Sign out', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.danger)),
                    onTap: () async {
                      final ok = await confirmAction(
                        context,
                        title: 'Sign out?',
                        message: 'You can sign back in with any demo persona.',
                        confirmLabel: 'Sign out',
                      );
                      if (ok && context.mounted) {
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Thought Leadership · v1.0 · Python + Flutter BLoC',
                style: TextStyle(fontSize: 9.5, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
