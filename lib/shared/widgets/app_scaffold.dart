import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/repositories/platform_repository.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/search/search_screen.dart';
import '../../core/theme/app_theme.dart';

class PlatformScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool showSearch;
  final bool showBell;
  final bool showBack;
  final PreferredSizeWidget? bottom;

  const PlatformScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.floatingActionButton,
    this.showSearch = true,
    this.showBell = true,
    this.showBack = false,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PlatformRepository>();
    return Scaffold(
      appBar: AppBar(
        leading: showBack ? const BackButton() : null,
        titleSpacing: showBack ? 0 : 18,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: AppColors.muted),
              ),
          ],
        ),
        actions: [
          if (showSearch)
            IconButton(
              tooltip: 'Search & Ask',
              icon: const Icon(Icons.search, size: 22),
              onPressed: () => pushSearch(context, repo),
            ),
          if (showBell)
            IconButton(
              tooltip: 'Notifications',
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none, size: 22),
                  Positioned(
                    right: -1,
                    top: -1,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle),
                    ),
                  ),
                ],
              ),
              onPressed: () => pushNotifications(context, repo),
            ),
          ...actions,
          const SizedBox(width: 6),
        ],
        bottom: bottom,
      ),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}

Future<void> pushSearch(BuildContext context, PlatformRepository repo) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => SearchScreen(repository: repo)),
  );
}

Future<void> pushNotifications(BuildContext context, PlatformRepository repo) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => NotificationsScreen(repository: repo)),
  );
}
