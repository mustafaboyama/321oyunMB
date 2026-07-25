import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moderation_domain/moderation_domain.dart';

import '../../../../app/providers/admin_providers.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _usernameController = TextEditingController();
  AdminRole _role = AdminRole.readOnly;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '3 2 1! Admin',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                const AppBadge(
                  label: 'Mock login — no real authentication',
                  tone: AppBadgeTone.warning,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Username',
                  controller: _usernameController,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<AdminRole>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: [
                    for (final role in AdminRole.values)
                      DropdownMenuItem(
                        value: role,
                        child: Text(_roleLabel(role)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _role = value ?? _role),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Sign in',
                  onPressed: () {
                    final username = _usernameController.text.trim();
                    ref
                        .read(adminAuthControllerProvider.notifier)
                        .signIn(
                          username: username.isEmpty ? 'admin' : username,
                          role: _role,
                        );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _roleLabel(AdminRole role) => switch (role) {
    AdminRole.superAdmin => 'Super Admin',
    AdminRole.gameAdmin => 'Game Admin',
    AdminRole.contentEditor => 'Content Editor',
    AdminRole.moderator => 'Moderator',
    AdminRole.support => 'Support',
    AdminRole.analyst => 'Analyst',
    AdminRole.marketing => 'Marketing',
    AdminRole.readOnly => 'Read Only',
  };
}
