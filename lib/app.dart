import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/repositories/platform_repository.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_bloc.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';

class ThoughtLeadershipApp extends StatelessWidget {
  final PlatformRepository repository;

  const ThoughtLeadershipApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PlatformRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => AuthBloc(repository)..add(AuthStarted()),
        child: MaterialApp(
          title: 'Thought Leadership',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const _Splash();
          case AuthStatus.authenticated:
            return MainShell(repository: context.read<PlatformRepository>());
          case AuthStatus.unauthenticated:
          case AuthStatus.submitting:
            return const LoginScreen();
        }
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF06B6D4)]),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 16),
            const Text(
              'Thought Leadership',
              style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.4),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF7DD3FC)),
            ),
            const SizedBox(height: 10),
            const Text(
              'Restoring your session…',
              style: TextStyle(color: Color(0xFF93A6C4), fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
