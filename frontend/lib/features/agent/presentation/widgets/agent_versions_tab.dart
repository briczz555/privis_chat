import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../../domain/entities/agent_version.dart';
import '../providers/agent_provider.dart';

class AgentVersionsTab extends ConsumerWidget {
  const AgentVersionsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final versions = ref.watch(agentVersionsProvider);

    return switch (versions) {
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
                  onPressed: () => ref.invalidate(agentVersionsProvider),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      AsyncData(:final value) => value.isEmpty
          ? const Center(child: Text('Belum ada versi tersimpan.'))
          : RefreshIndicator(
              onRefresh: () async => ref.invalidate(agentVersionsProvider),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: value.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) => _VersionTile(
                  version: value[index],
                  onRestore: () => _restore(context, ref, value[index]),
                ),
              ),
            ),
    };
  }

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    AgentVersion version,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pulihkan versi ini?'),
        content: const Text(
          'Soul dan memory saat ini akan diganti dengan isi versi yang dipilih.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref
          .read(agentControllerProvider.notifier)
          .restoreVersion(version.id);
      if (!context.mounted) {
        return;
      }
      ref.invalidate(agentVersionsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Versi agent dipulihkan.')),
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

class _VersionTile extends StatelessWidget {
  const _VersionTile({required this.version, required this.onRestore});

  final AgentVersion version;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.history, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    version.noteLabel,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    formatDateTime(version.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Soul ${version.soulLength} · Memory ${version.memoryLength} karakter',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onRestore, child: const Text('Pulihkan')),
          ],
        ),
      ),
    );
  }
}
