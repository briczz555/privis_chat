import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../../domain/entities/workspace.dart';
import '../providers/workspace_provider.dart';

class WorkspaceInstructionsTab extends ConsumerStatefulWidget {
  const WorkspaceInstructionsTab({super.key, required this.workspace});

  final Workspace workspace;

  @override
  ConsumerState<WorkspaceInstructionsTab> createState() =>
      _WorkspaceInstructionsTabState();
}

class _WorkspaceInstructionsTabState
    extends ConsumerState<WorkspaceInstructionsTab> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _error;

  bool get _canEdit => widget.workspace.canManageMembers;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.workspace.instructions);
  }

  @override
  void didUpdateWidget(covariant WorkspaceInstructionsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_saving &&
        widget.workspace.instructions != oldWidget.workspace.instructions) {
      _controller.text = widget.workspace.instructions;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref.read(workspaceRepositoryProvider).update(
            id: widget.workspace.id,
            instructions: _controller.text,
          );
      if (!mounted) {
        return;
      }
      ref.invalidate(workspaceDetailProvider(widget.workspace.id));
      ref.invalidate(workspaceListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Instruksi workspace disimpan.')),
      );
    } catch (error) {
      if (mounted) {
        setState(() => _error = messageFromError(error));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_canEdit) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Hanya owner dan admin workspace yang dapat mengubah instruksi.',
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            'Instruksi Proyek',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Konteks dan aturan yang dipakai agent saat bekerja di workspace ini.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            readOnly: !_canEdit,
            minLines: 16,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            style: const TextStyle(fontFamily: 'monospace', height: 1.5),
            decoration: const InputDecoration(
              alignLabelWithHint: true,
              hintText: 'Contoh: Proyek ini memakai Flutter + Go. '
                  'Selalu tulis test dan perbarui OpenAPI.',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (_canEdit)
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text('Simpan instruksi'),
            ),
        ],
      ),
    );
  }
}
