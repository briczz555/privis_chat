import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../providers/agent_provider.dart';

class AgentEditorTab extends ConsumerWidget {
  const AgentEditorTab({super.key, required this.isSoul});

  final bool isSoul;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(agentControllerProvider);

    return switch (profile) {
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
                  onPressed: () => ref.invalidate(agentControllerProvider),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      AsyncData(:final value) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _AgentEditorForm(
            title: isSoul ? 'Soul Agent' : 'Memory Agent',
            description: isSoul
                ? 'Identitas, gaya bahasa, dan aturan kerja agent pribadimu.'
                : 'Fakta, preferensi, dan keputusan yang perlu diingat agent.',
            initialValue: isSoul ? value.soulMd : value.memoryMd,
            onSave: (content) {
              final controller = ref.read(agentControllerProvider.notifier);
              return isSoul
                  ? controller.saveSoul(content)
                  : controller.saveMemory(content);
            },
          ),
        ),
    };
  }
}

class _AgentEditorForm extends StatefulWidget {
  const _AgentEditorForm({
    required this.title,
    required this.description,
    required this.initialValue,
    required this.onSave,
  });

  final String title;
  final String description;
  final String initialValue;
  final Future<void> Function(String content) onSave;

  @override
  State<_AgentEditorForm> createState() => _AgentEditorFormState();
}

class _AgentEditorFormState extends State<_AgentEditorForm> {
  late final TextEditingController _controller;
  bool _saving = false;
  bool _dirty = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _AgentEditorForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Jangan timpa ketikan user yang belum disimpan saat tab sebelah berubah.
    if (!_dirty && widget.initialValue != oldWidget.initialValue) {
      _controller.text = widget.initialValue;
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
      await widget.onSave(_controller.text);
      if (mounted) {
        setState(() => _dirty = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.title} disimpan.')),
        );
      }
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
    final length = _controller.text.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          widget.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _controller,
          minLines: 14,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          style: const TextStyle(fontFamily: 'monospace', height: 1.5),
          decoration: const InputDecoration(
            alignLabelWithHint: true,
            hintText: 'Tulis dalam format Markdown…',
          ),
          onChanged: (_) => setState(() => _dirty = true),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text(
              '$length karakter',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            if (_error != null)
              Flexible(
                child: Text(
                  _error!,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('Simpan'),
        ),
      ],
    );
  }
}
