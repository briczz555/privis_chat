import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entities/workspace_member.dart';
import '../providers/workspace_provider.dart';

class WorkspaceMembersTab extends ConsumerWidget {
  const WorkspaceMembersTab({super.key, required this.workspace});

  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(workspaceMembersProvider(workspace.id));

    return switch (members) {
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(messageFromError(error), textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () =>
                      ref.invalidate(workspaceMembersProvider(workspace.id)),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      AsyncData(:final value) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${value.length} anggota',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (workspace.canManageMembers)
                    FilledButton.tonalIcon(
                      onPressed: () => _addMember(context, ref),
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: const Text('Tambah'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(workspaceMembersProvider(workspace.id)),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  itemCount: value.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final member = value[index];
                    return _MemberTile(
                      workspace: workspace,
                      member: member,
                      onChangeRole: (role) =>
                          _changeRole(context, ref, member, role),
                      onRemove: () => _remove(context, ref, member),
                      onTransfer: () => _transfer(context, ref, member),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
    };
  }

  Future<void> _addMember(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_AddMemberResult>(
      context: context,
      builder: (_) => _AddMemberDialog(canAddAdmin: workspace.isOwner),
    );
    if (result == null) {
      return;
    }

    try {
      await ref.read(workspaceRepositoryProvider).addMember(
            workspaceId: workspace.id,
            email: result.email,
            role: result.role,
          );
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceMembersProvider(workspace.id));
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anggota ditambahkan.')),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }

  Future<void> _changeRole(
    BuildContext context,
    WidgetRef ref,
    WorkspaceMember member,
    String role,
  ) async {
    try {
      await ref.read(workspaceRepositoryProvider).updateMemberRole(
            workspaceId: workspace.id,
            userId: member.userId,
            role: role,
          );
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceMembersProvider(workspace.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Role ${member.name} diperbarui.')),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    WorkspaceMember member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluarkan anggota?'),
        content: Text('${member.name} akan kehilangan akses ke workspace ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluarkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(workspaceRepositoryProvider).removeMember(
            workspaceId: workspace.id,
            userId: member.userId,
          );
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceMembersProvider(workspace.id));
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anggota dikeluarkan.')),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }

  Future<void> _transfer(
    BuildContext context,
    WidgetRef ref,
    WorkspaceMember member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pindahkan ownership?'),
        content: Text(
          '${member.name} akan menjadi owner. Kamu akan turun menjadi admin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pindahkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(workspaceRepositoryProvider).transferOwner(
            workspaceId: workspace.id,
            userId: member.userId,
          );
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceMembersProvider(workspace.id));
      ref.invalidate(workspaceDetailProvider(workspace.id));
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ownership workspace dipindahkan.')),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.workspace,
    required this.member,
    required this.onChangeRole,
    required this.onRemove,
    required this.onTransfer,
  });

  final Workspace workspace;
  final WorkspaceMember member;
  final ValueChanged<String> onChangeRole;
  final VoidCallback onRemove;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = member.name.isEmpty ? '?' : member.name[0].toUpperCase();
    final actions = _actionsFor();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.secondaryContainer,
              child: Text(
                initial,
                style: TextStyle(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name, style: theme.textTheme.titleMedium),
                  Text(
                    member.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      _RoleTag(role: member.role),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Bergabung ${formatDateTime(member.joinedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (actions.isNotEmpty)
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'remove') {
                    onRemove();
                  } else if (value == 'transfer') {
                    onTransfer();
                  } else if (value.startsWith('role:')) {
                    onChangeRole(value.substring('role:'.length));
                  }
                },
                itemBuilder: (context) => actions,
              ),
          ],
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _actionsFor() {
    if (workspace.role == 'owner' && member.role != 'owner') {
      return [
        for (final role in const ['admin', 'editor', 'viewer'])
          if (role != member.role)
            PopupMenuItem(
              value: 'role:$role',
              child: Text('Jadikan ${_roleLabel(role)}'),
            ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'transfer',
          child: Text('Jadikan owner'),
        ),
        const PopupMenuItem(
          value: 'remove',
          child: Text('Keluarkan'),
        ),
      ];
    }

    if (workspace.role == 'admin' &&
        (member.role == 'editor' || member.role == 'viewer')) {
      return [
        for (final role in const ['editor', 'viewer'])
          if (role != member.role)
            PopupMenuItem(
              value: 'role:$role',
              child: Text('Jadikan ${_roleLabel(role)}'),
            ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'remove',
          child: Text('Keluarkan'),
        ),
      ];
    }

    return const [];
  }
}

class _RoleTag extends StatelessWidget {
  const _RoleTag({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _roleLabel(role),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

String _roleLabel(String role) {
  return switch (role) {
    'owner' => 'Owner',
    'admin' => 'Admin',
    'editor' => 'Editor',
    'viewer' => 'Viewer',
    _ => role,
  };
}

class _AddMemberResult {
  const _AddMemberResult({required this.email, required this.role});

  final String email;
  final String role;
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog({required this.canAddAdmin});

  final bool canAddAdmin;

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String _role = 'editor';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      _AddMemberResult(
        email: _emailController.text.trim(),
        role: _role,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Anggota'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email user',
                  helperText: 'User harus sudah memiliki akun.',
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty || !email.contains('@')) {
                    return 'Email tidak valid.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [
                  const DropdownMenuItem(
                    value: 'editor',
                    child: Text('Editor'),
                  ),
                  const DropdownMenuItem(
                    value: 'viewer',
                    child: Text('Viewer'),
                  ),
                  if (widget.canAddAdmin)
                    const DropdownMenuItem(
                      value: 'admin',
                      child: Text('Admin'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _role = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Tambah')),
      ],
    );
  }
}
