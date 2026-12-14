import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../workspace/domain/entities/workspace.dart';
import '../../../workspace/presentation/providers/workspace_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.value;
    if (user == null) {
      return Scaffold(
        body: Center(
          child: auth.hasError
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        messageFromError(auth.error!),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton(
                        onPressed: () =>
                            ref.invalidate(authControllerProvider),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Perangkat aktif',
            onPressed: () => context.push(AppRoutes.devicesPath),
            icon: const Icon(Icons.devices_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout(context, ref);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'logout', child: Text('Keluar')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _WelcomeCard(user: user),
          const SizedBox(height: AppSpacing.lg),
          const _WorkspaceSection(),
          const SizedBox(height: AppSpacing.lg),
          if (user.isAdmin) ...[
            _SectionTitle(title: 'Administrasi'),
            const SizedBox(height: AppSpacing.sm),
            _MenuTile(
              icon: Icons.group_outlined,
              title: 'Manajemen Pengguna',
              subtitle: 'Buat akun, atur role, reset password',
              onTap: () => context.push(AppRoutes.adminUsersPath),
            ),
            const SizedBox(height: AppSpacing.sm),
            _MenuTile(
              icon: Icons.receipt_long_outlined,
              title: 'Audit Log',
              subtitle: 'Riwayat aktivitas login dan perubahan data',
              onTap: () => context.push(AppRoutes.adminAuditPath),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _SectionTitle(title: 'Akun'),
          const SizedBox(height: AppSpacing.sm),
          _MenuTile(
            icon: Icons.devices_outlined,
            title: 'Perangkat Aktif',
            subtitle: 'Lihat dan cabut sesi login',
            onTap: () => context.push(AppRoutes.devicesPath),
          ),
          const SizedBox(height: AppSpacing.sm),
          _MenuTile(
            icon: Icons.monitor_heart_outlined,
            title: 'Diagnostik Server',
            subtitle: 'Status API dan koneksi database',
            onTap: () => context.push(AppRoutes.healthPath),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Versi 0.3.0 · M3',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content: const Text('Kamu perlu login lagi untuk melanjutkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = user.name.isEmpty ? '?' : user.name[0].toUpperCase();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                initial,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: theme.textTheme.titleLarge),
                  Text(
                    user.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Chip(
                        label: Text(user.isAdmin ? 'Admin' : 'Member'),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Login terakhir: ${formatDateTime(user.lastLoginAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _WorkspaceSection extends ConsumerWidget {
  const _WorkspaceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaces = ref.watch(workspaceListProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: 'Workspace'),
        const SizedBox(height: AppSpacing.sm),
        switch (workspaces) {
          AsyncLoading() => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: LinearProgressIndicator(),
            ),
          AsyncError(:final error) => Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(messageFromError(error)),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: () => ref.invalidate(workspaceListProvider),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
          AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < value.length; index++) ...[
                  _WorkspaceTile(
                    workspace: value[index],
                    onTap: () => context.push(
                      AppRoutes.workspaceDetailPath(value[index].id),
                    ),
                  ),
                  if (index < value.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                if (value.isEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text(
                      'Belum ada workspace.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton.tonalIcon(
                  onPressed: () => _create(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Buat workspace proyek'),
                ),
              ],
            ),
        },
      ],
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateWorkspaceDialog(),
    );
    if (name == null) {
      return;
    }

    try {
      final created =
          await ref.read(workspaceRepositoryProvider).create(name: name);
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workspace proyek dibuat.')),
      );
      context.push(AppRoutes.workspaceDetailPath(created.id));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }
}

class _WorkspaceTile extends StatelessWidget {
  const _WorkspaceTile({required this.workspace, required this.onTap});

  final Workspace workspace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPersonal = workspace.isPersonal;
    final subtitle = isPersonal
        ? 'Workspace pribadi'
        : '${_workspaceRoleLabel(workspace.role)} · '
            '${workspace.memberCount} anggota';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            isPersonal ? Icons.person_outline : Icons.folder_outlined,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(workspace.name),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

String _workspaceRoleLabel(String role) {
  return switch (role) {
    'owner' => 'Owner',
    'admin' => 'Admin',
    'editor' => 'Editor',
    'viewer' => 'Viewer',
    _ => role,
  };
}

class _CreateWorkspaceDialog extends StatefulWidget {
  const _CreateWorkspaceDialog();

  @override
  State<_CreateWorkspaceDialog> createState() => _CreateWorkspaceDialogState();
}

class _CreateWorkspaceDialogState extends State<_CreateWorkspaceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Workspace Proyek Baru'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nama workspace',
              hintText: 'Contoh: Proyek Alpha',
            ),
            validator: (value) {
              final name = value?.trim() ?? '';
              if (name.isEmpty || name.length > 120) {
                return 'Nama harus 1–120 karakter.';
              }
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Buat')),
      ],
    );
  }
}
