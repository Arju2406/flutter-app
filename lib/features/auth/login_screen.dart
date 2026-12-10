import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_widgets.dart';
import 'auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: AppConfig.demoEmail);
  final _password = TextEditingController(text: AppConfig.demoPassword);
  final _server = TextEditingController(text: AppConfig.defaultApiBaseUrl);
  bool _obscure = true;
  bool _serverSynced = false;

  static const _demoUsers = [
    ('Priya Raman', 'Innovation Program Lead', 'priya.raman@northstar.example'),
    ('Arjun Mehta', 'Principal AI Engineer', 'arjun.mehta@northstar.example'),
    ('Sara Khan', 'Lead Data Scientist', 'sara.khan@northstar.example'),
    ('Tom Becker', 'Security Architect', 'tom.becker@northstar.example'),
  ];

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _server.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
          AuthLoginSubmitted(
            email: _email.text.trim(),
            password: _password.text,
            baseUrl: _server.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;

    if (!_serverSynced && state.baseUrl.isNotEmpty) {
      _serverSynced = true;
      _server.text = state.baseUrl;
    }

    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF101D33), Color(0xFF1E1B4B), Color(0xFF0A1424)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
                            ),
                          ),
                          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Thought Leadership',
                              style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.4),
                            ),
                            Text(
                              'THINK · CHALLENGE · CONQUER',
                              style: TextStyle(color: Color(0xFF7DD3FC), fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 1.1),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Turn meaningful problems\ninto proven outcomes.',
                      style: TextStyle(color: Colors.white, fontSize: 27, height: 1.18, fontWeight: FontWeight.w800, letterSpacing: -0.8),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Discover, develop, challenge, prove and amplify innovation across the enterprise.',
                      style: TextStyle(color: Color(0xFFB6C6E4), fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(color: Color(0x33000000), blurRadius: 40, offset: Offset(0, 18)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sign in', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          const Text(
                            'Demo environment — any password is accepted.',
                            style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                          ),
                          const SizedBox(height: 16),
                          if (state.error != null) ...[
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDECEC),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline, size: 17, color: AppColors.danger),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.error!,
                                      style: const TextStyle(fontSize: 11.5, color: AppColors.danger, height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Work email',
                              prefixIcon: Icon(Icons.alternate_email, size: 18),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _password,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline, size: 18),
                              suffixIcon: IconButton(
                                icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              childrenPadding: const EdgeInsets.only(bottom: 6),
                              leading: const Icon(Icons.dns_outlined, size: 18, color: AppColors.muted),
                              title: const Text('API server', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkSoft)),
                              subtitle: Text(
                                _server.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10, color: AppColors.muted),
                              ),
                              children: [
                                TextField(
                                  controller: _server,
                                  keyboardType: TextInputType.url,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    labelText: 'Base URL',
                                    hintText: 'https://your-tunnel.trycloudflare.com',
                                    prefixIcon: Icon(Icons.link, size: 17),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Use the Cloudflare tunnel URL printed by backend/tunnel.ps1. It can be changed here anytime.',
                                  style: TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: state.status == AuthStatus.submitting ? null : _submit,
                              child: state.status == AuthStatus.submitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('Sign in'),
                                        SizedBox(width: 7),
                                        Icon(Icons.arrow_forward, size: 17),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Demo personas',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.4),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _demoUsers
                                .map(
                                  (u) => ActionChip(
                                    avatar: AvatarCircle(name: u.$1, size: 20),
                                    label: Text(u.$1, style: const TextStyle(fontSize: 10.5)),
                                    onPressed: () {
                                      setState(() {
                                        _email.text = u.$3;
                                        _password.text = AppConfig.demoPassword;
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LifecycleDot(label: 'Discover', color: Color(0xFF60A5FA)),
                        _LifecycleDot(label: 'Think', color: Color(0xFFC4B5FD)),
                        _LifecycleDot(label: 'Challenge', color: Color(0xFFFCD34D)),
                        _LifecycleDot(label: 'Conquer', color: Color(0xFF6EE7B7)),
                        _LifecycleDot(label: 'Amplify', color: Color(0xFFF9A8D4)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Every idea connected to a validated problem, accountable owner, measurable baseline, evidence and reuse path.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF93A6C4), fontSize: 10.5, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LifecycleDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LifecycleDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 3),
          Text(label, style: const TextStyle(color: Color(0xFFB6C6E4), fontSize: 8.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
