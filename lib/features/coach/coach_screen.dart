import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/auth_bloc.dart';
import '../records/record_form_screen.dart';
import 'coach_bloc.dart';

class CoachScreen extends StatelessWidget {
  final PlatformRepository repository;

  const CoachScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CoachBloc(repository),
      child: _CoachView(repository: repository),
    );
  }
}

class _CoachView extends StatefulWidget {
  final PlatformRepository repository;

  const _CoachView({required this.repository});

  @override
  State<_CoachView> createState() => _CoachViewState();
}

class _CoachViewState extends State<_CoachView> {
  final _input = TextEditingController();
  bool _creating = false;
  bool _savedShown = false;

  static const _examples = [
    ('KYC documents', 'Our onboarding team manually checks identity and address documents for KYC. It takes 18 minutes per application, 38% need rework, and cycle time is 3.5 days. Analysts cannot easily evidence why a document was accepted.'),
    ('Invoice exceptions', 'Accounts payable handles 3,900 invoice exceptions each month across SAP and supplier portals. Analysts investigate mismatches manually, cycle time is 11 days, and 22% age beyond 30 days. We want touchless resolution with strong controls.'),
    ('Contact-center knowledge', 'Contact-center agents search seven knowledge portals to answer policy questions. Average handle time is 11.4 minutes, repeat contacts are 24%, and CSAT is 71 against an 85 target. Content is often stale or conflicting.'),
  ];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _createIdea(CoachState state) async {
    final result = state.result;
    if (result == null) return;
    if (state.accepted.isEmpty) {
      showAppSnackBar(context, 'Accept at least one suggestion before creating an idea draft.', error: true);
      return;
    }
    setState(() => _creating = true);
    try {
      final meta = await widget.repository.collectionMeta('ideas');
      String text(String key) => state.accepted.contains(key) ? (result.textFor(key) ?? '') : '';
      final user = context.read<AuthBloc>().state.user;
      final prefill = <String, dynamic>{
        'Idea Title': text('title').isNotEmpty ? text('title') : 'New idea from AI coaching',
        'Idea Owner': user?.name ?? '',
        'Problem Context': result.input,
        'Solution Summary': text('approach').split('\n').first,
        'Detailed Solution': [text('approach'), text('ai')].where((e) => e.isNotEmpty).join('\n\n'),
        'Technology': text('tech').split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'AI / Agent Opportunity': ['GenAI', 'Agentic AI'],
        'Solution Type': 'AI',
        'Reusable Across Teams': true,
        'Reusable Components': text('reuse'),
        'Supporting Information': ['AI coaching session (simulated)'],
        'Board Stage': 'Submitted',
      };
      if (!mounted) return;
      setState(() => _creating = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RecordFormScreen(
            repository: widget.repository,
            collection: 'ideas',
            meta: meta,
            prefill: prefill,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _creating = false);
      showAppSnackBar(context, 'Could not open the idea form: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CoachBloc, CoachState>(
      listener: (context, state) {
        if (state.error != null) {
          showAppSnackBar(context, state.error!, error: true);
        }
        if (state.saved && !_savedShown) {
          _savedShown = true;
          showAppSnackBar(context, 'Coaching session saved');
        }
        if (!state.saved) _savedShown = false;
      },
      builder: (context, state) {
        final result = state.result;
        return PlatformScaffold(
          title: 'AI Idea Coach',
          subtitle: 'Think · simulated AI · human review required',
          showBack: true,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFF5F3FF), Color(0xFFEFFAFF)]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE4E4FB)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome, size: 19, color: AppColors.think),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Sharpen the problem, explore solution options, suggest KPIs and draft a bounded POC hypothesis. Suggestions are advisory — review, edit, accept or reject each one.',
                        style: TextStyle(fontSize: 11.5, height: 1.55, color: Color(0xFF4C1D95)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Describe the problem', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    const Text(
                      'Problem, current process, pain points, constraints and objective.',
                      style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _input,
                      minLines: 5,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        hintText: 'Example: Our onboarding team manually checks identity documents…',
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _examples
                          .map((example) => ActionChip(
                                label: Text(example.$1, style: const TextStyle(fontSize: 10.5)),
                                onPressed: () {
                                  _input.text = example.$2;
                                  _input.selection = TextSelection.collapsed(offset: _input.text.length);
                                },
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.status == CoachStatus.loading
                            ? null
                            : () => context.read<CoachBloc>().add(CoachGenerate(_input.text)),
                        icon: state.status == CoachStatus.loading
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.auto_awesome, size: 18),
                        label: const Text('Generate coaching suggestions'),
                      ),
                    ),
                  ],
                ),
              ),
              if (result != null) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Coaching output', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                    ),
                    TextButton(
                      onPressed: () => context.read<CoachBloc>().add(CoachAcceptAll()),
                      child: const Text('Accept all', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(5)),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 10, color: AppColors.think),
                          SizedBox(width: 4),
                          Text('SIMULATED AI', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: AppColors.think, letterSpacing: 0.4)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        result.generatedAt.isNotEmpty ? result.generatedAt.replaceFirst('T', ' ').split('.').first : '',
                        style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...result.suggestions.map((suggestion) {
                  final accepted = state.accepted.contains(suggestion.key);
                  final rejected = state.rejected.contains(suggestion.key);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: accepted ? const Color(0xFFF7FFFB) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accepted
                              ? const Color(0xFFA7F3D0)
                              : rejected
                                  ? AppColors.line
                                  : AppColors.line,
                        ),
                      ),
                      child: Opacity(
                        opacity: rejected ? 0.55 : 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    suggestion.label,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (accepted)
                                  const StatusChip(text: 'Accepted', small: true)
                                else if (rejected)
                                  const StatusChip(text: 'Rejected', small: true)
                                else
                                  const StatusChip(text: 'Review', small: true),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              suggestion.text,
                              style: const TextStyle(fontSize: 11.5, height: 1.55, color: AppColors.inkSoft),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: () => context.read<CoachBloc>().add(CoachAccept(suggestion.key)),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 32),
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                  ),
                                  child: const Text('Accept', style: TextStyle(fontSize: 10.5)),
                                ),
                                const SizedBox(width: 6),
                                TextButton(
                                  onPressed: () => context.read<CoachBloc>().add(CoachReject(suggestion.key)),
                                  style: TextButton.styleFrom(minimumSize: const Size(0, 32)),
                                  child: const Text('Reject', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.saving ? null : () => context.read<CoachBloc>().add(CoachSaveSession()),
                        icon: state.saving
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.bookmark_border, size: 17),
                        label: const Text('Save session'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _creating ? null : () => _createIdea(state),
                        icon: _creating
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.lightbulb_outline, size: 17),
                        label: const Text('Create idea'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  result.notice,
                  style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1.5),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
