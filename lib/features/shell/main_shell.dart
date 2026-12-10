import 'package:flutter/material.dart';

import '../../core/repositories/platform_repository.dart';
import '../home/home_screen.dart';
import '../more/more_screen.dart';
import '../records/records_screen.dart';

class MainShell extends StatefulWidget {
  final PlatformRepository repository;

  const MainShell({super.key, required this.repository});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(repository: widget.repository),
      RecordsScreen(
        repository: widget.repository,
        collection: 'problems',
        title: 'Problem Bank',
        searchHint: 'Search problems, pain points or owners…',
      ),
      RecordsScreen(
        repository: widget.repository,
        collection: 'ideas',
        title: 'Explore Ideas',
        searchHint: 'Search ideas, solutions or technology…',
      ),
      RecordsScreen(
        repository: widget.repository,
        collection: 'pocs',
        title: 'POC Workspace',
        searchHint: 'Search experiments, owners or hypotheses…',
      ),
      MoreScreen(repository: widget.repository),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.lightbulb_outline), selectedIcon: Icon(Icons.lightbulb), label: 'Ideas'),
          NavigationDestination(icon: Icon(Icons.rocket_launch_outlined), selectedIcon: Icon(Icons.rocket_launch), label: 'POCs'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'More'),
        ],
      ),
    );
  }
}
