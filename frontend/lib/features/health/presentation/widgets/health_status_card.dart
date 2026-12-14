import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/exceptions/network_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/health_entity.dart';

class HealthStatusCard extends StatelessWidget {
  const HealthStatusCard({
    super.key,
    required this.health,
    required this.onRetry,
  });

  final AsyncValue<HealthEntity> health;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    switch (health) {
      case AsyncLoading<HealthEntity>():
        content = const _LoadingState();
      case AsyncError<HealthEntity>(:final error):
        content = _ErrorState(
          message: _messageFor(error),
          onRetry: onRetry,
        );
      case AsyncData<HealthEntity>(:final value):
        content = _SuccessState(entity: value);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: content,
      ),
    );
  }

  String _messageFor(Object error) {
    if (error is NetworkException) {
      return error.message;
    }
    return 'Terjadi kesalahan tak terduga.';
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(child: Text('Menghubungi server…')),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: theme.colorScheme.error),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Belum terhubung',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(message, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Coba lagi'),
        ),
      ],
    );
  }
}

class _SuccessState extends StatelessWidget {
  const _SuccessState({required this.entity});

  final HealthEntity entity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final healthy = entity.isHealthy;
    final accent = healthy ? AppColors.success : AppColors.warning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              healthy ? Icons.check_circle_outline : Icons.warning_amber_outlined,
              color: accent,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              healthy ? 'Terhubung' : 'Terhubung sebagian',
              style: theme.textTheme.titleMedium?.copyWith(color: accent),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(label: 'Status API', value: entity.status),
        _InfoRow(label: 'Database', value: entity.database),
        _InfoRow(label: 'Versi', value: entity.version),
        _InfoRow(
          label: 'Waktu server',
          value: entity.time?.toLocal().toString().split('.').first ?? '-',
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
