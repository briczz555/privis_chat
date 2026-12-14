import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../../../agent/presentation/widgets/agent_editor_tab.dart';
import '../../../agent/presentation/widgets/agent_versions_tab.dart';
import '../../domain/entities/workspace.dart';
import '../providers/workspace_provider.dart';
import '../widgets/workspace_instructions_tab.dart';
import '../widgets/workspace_members_tab.dart';

class WorkspaceDetailScreen extends ConsumerWidget {
  const WorkspaceDetailScreen({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaceAsync = ref.watch(workspaceDetailProvider(workspaceId));
    final workspace = workspaceAsync.value;

    // Tampilkan data lama selama refresh agar tab dan state lokal tidak remount.
    if (workspace != null) {
      return _WorkspaceView(workspace: workspace);
    }

    if (workspaceAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                messageFromError(workspaceAsync.error!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () =>
                    ref.invalidate(workspaceDetailProvider(workspaceId)),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkspaceView extends ConsumerWidget {
  const _WorkspaceView({required this.workspace});

  final Workspace workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPersonal = workspace.isPersonal;
    final tabCount = isPersonal ? 3 : 2;

    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        appBar: AppBar(
          title: Text(workspace.name),
          actions: [
            if (!isPersonal && workspace.canManageMembers)
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'rename':
                      _rename(context, ref);
                    case 'archive':
                      _archive(context, ref);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'rename',
                    child: Text('Ubah nama'),
                  ),
                  if (workspace.isOwner)
                    const PopupMenuItem(
                      value: 'archive',
                      child: Text('Arsipkan workspace'),
                    ),
                ],
              ),
          ],
          bottom: TabBar(
            tabs: isPersonal
                ? const [
                    Tab(icon: Icon(Icons.psychology_outlined), text: 'Soul'),
                    Tab(icon: Icon(Icons.memory_outlined), text: 'Memory'),
                    Tab(icon: Icon(Icons.history), text: 'Riwayat'),
                  ]
                : const [
                    Tab(
                      icon: Icon(Icons.article_outlined),
                      text: 'Instruksi',
                    ),
                    Tab(icon: Icon(Icons.group_outlined), text: 'Anggota'),
                  ],
          ),
        ),
        body: TabBarView(
          children: isPersonal
              ? const [
                  AgentEditorTab(isSoul: true),
                  AgentEditorTab(isSoul: false),
                  AgentVersionsTab(),
                ]
              : [
                  WorkspaceInstructionsTab(workspace: workspace),
                  WorkspaceMembersTab(workspace: workspace),
                ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameWorkspaceDialog(initialName: workspace.name),
    );
    if (name == null || name == workspace.name) {
      return;
    }

    try {
      await ref.read(workspaceRepositoryProvider).update(
            id: workspace.id,
            name: name,
          );
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceDetailProvider(workspace.id));
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama workspace diperbarui.')),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arsipkan workspace?'),
        content: Text(
          '${workspace.name} akan hilang dari daftar workspace. '
          'Tindakan ini belum bisa dibatalkan dari aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Arsipkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(workspaceRepositoryProvider).archive(workspace.id);
      if (!context.mounted) {
        return;
      }
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workspace diarsipkan.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.homePath);
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messageFromError(error))),
        );
      }
    }
  }
}

class _RenameWorkspaceDialog extends StatefulWidget {
  const _RenameWorkspaceDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameWorkspaceDialog> createState() => _RenameWorkspaceDialogState();
}

class _RenameWorkspaceDialogState extends State<_RenameWorkspaceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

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
      title: const Text('Ubah Nama Workspace'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nama workspace'),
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
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
