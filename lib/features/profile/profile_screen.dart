import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/models.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/auth_bloc.dart';

class ProfileScreen extends StatelessWidget {
  final PlatformRepository repository;

  const ProfileScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.error != null) {
          showAppSnackBar(context, state.error!, error: true);
        }
      },
      builder: (context, state) {
        final user = state.user;
        if (user == null) return const Scaffold(body: LoadingView());
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const Text('My Profile'),
            actions: [
              IconButton(
                tooltip: 'Edit profile',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _editProfile(context, user),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              AppCard(
                child: Row(
                  children: [
                    AvatarCircle(name: user.name, size: 58),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(
                            '${user.designation} · ${user.department}',
                            style: const TextStyle(fontSize: 11, color: AppColors.muted),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: user.roles.map((role) => StatusChip(text: role, small: true)).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    InfoRow(label: 'Email', value: user.email),
                    InfoRow(label: 'Business unit', value: user.businessUnit),
                    InfoRow(label: 'Account / project', value: user.account),
                    InfoRow(label: 'Department', value: user.department),
                    InfoRow(label: 'Location', value: user.location),
                    InfoRow(label: 'Manager', value: user.manager),
                    InfoRow(label: 'Employee ID', value: user.employeeId),
                    InfoRow(
                      label: 'Status',
                      value: user.raw['Active Status'] == true ? 'Active' : 'Inactive',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (user.skills.isNotEmpty) ...[
                SectionHeading(title: 'Skills & expertise', icon: Icons.workspace_premium_outlined),
                AppCard(child: TagWrap(values: user.skills, color: AppColors.discover)),
                const SizedBox(height: 12),
              ],
              if (user.interests.isNotEmpty) ...[
                SectionHeading(title: 'Areas of interest', icon: Icons.interests_outlined),
                AppCard(child: TagWrap(values: user.interests, color: AppColors.think)),
                const SizedBox(height: 12),
              ],
              SectionHeading(title: 'Notifications', icon: Icons.notifications_none),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Delivery preferences', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                    const SizedBox(height: 6),
                    TagWrap(values: user.notificationPrefs),
                    const SizedBox(height: 7),
                    const Text(
                      'Preferences apply to in-app, email and Teams delivery. Critical action-required notifications are always delivered.',
                      style: TextStyle(fontSize: 10, color: AppColors.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.dns_outlined, size: 17, color: AppColors.muted),
                        const SizedBox(width: 8),
                        const Expanded(child: Text('API server', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                        Flexible(
                          child: Text(
                            repository.baseUrl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The app connects to the live Cloudflare tunnel. Change the URL on the sign-in screen if the tunnel restarts.',
                      style: TextStyle(fontSize: 10, color: AppColors.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await confirmAction(
                    context,
                    title: 'Sign out?',
                    message: 'You will need your email and the API URL to sign back in.',
                    confirmLabel: 'Sign out',
                  );
                  if (ok && context.mounted) {
                    context.read<AuthBloc>().add(AuthLogoutRequested());
                  }
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Sign out'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editProfile(BuildContext context, UserModel user) async {
    final patch = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => _ProfileEditSheet(user: user),
    );
    if (patch != null && context.mounted) {
      context.read<AuthBloc>().add(AuthProfileUpdateRequested(patch));
      showAppSnackBar(context, 'Profile updated');
    }
  }
}

class _ProfileEditSheet extends StatefulWidget {
  final UserModel user;

  const _ProfileEditSheet({required this.user});

  @override
  State<_ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<_ProfileEditSheet> {
  late final TextEditingController _name;
  late final TextEditingController _designation;
  late final TextEditingController _location;
  late final TextEditingController _unit;
  late final TextEditingController _skills;
  late final TextEditingController _interests;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.user.name);
    _designation = TextEditingController(text: widget.user.designation);
    _location = TextEditingController(text: widget.user.location);
    _unit = TextEditingController(text: widget.user.businessUnit);
    _skills = TextEditingController(text: widget.user.skills.join(', '));
    _interests = TextEditingController(text: widget.user.interests.join(', '));
  }

  @override
  void dispose() {
    _name.dispose();
    _designation.dispose();
    _location.dispose();
    _unit.dispose();
    _skills.dispose();
    _interests.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Edit profile', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
                const SizedBox(height: 10),
                TextField(controller: _designation, decoration: const InputDecoration(labelText: 'Designation')),
                const SizedBox(height: 10),
                TextField(controller: _unit, decoration: const InputDecoration(labelText: 'Business unit')),
                const SizedBox(height: 10),
                TextField(controller: _location, decoration: const InputDecoration(labelText: 'Location')),
                const SizedBox(height: 10),
                TextField(controller: _skills, decoration: const InputDecoration(labelText: 'Skills (comma separated)')),
                const SizedBox(height: 10),
                TextField(controller: _interests, decoration: const InputDecoration(labelText: 'Interests (comma separated)')),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(context, {
                            'Name': _name.text.trim(),
                            'Designation': _designation.text.trim(),
                            'Business Unit': _unit.text.trim(),
                            'Location': _location.text.trim(),
                            'Skills / Expertise': _skills.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                            'Areas of Interest': _interests.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                          });
                        },
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
