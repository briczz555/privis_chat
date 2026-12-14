import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatting.dart';
import '../../domain/entities/audit_log_entry.dart';
import '../providers/admin_provider.dart';

class AuditLogsScreen extends ConsumerWidget {
  const AuditLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(auditLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Log'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(auditLogsProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (logs) {
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        AsyncError(:final error) => _ErrorState(
            message: messageFromError(error),
            onRetry: () => ref.invalidate(auditLogsProvider),
          ),
        AsyncData(:final value) => value.isEmpty
            ? const Center(child: Text('Belum ada aktivitas.'))
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(auditLogsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: value.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) =>
                      _AuditLogTile(entry: value[index]),
                ),
              ),
      },
    );
  }
}

class _AuditLogTile extends StatelessWidget {
  const _AuditLogTile({required this.entry});

  final AuditLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actor = entry.actorName?.isNotEmpty == true
        ? entry.actorName!
        : entry.actorEmail?.isNotEmpty == true
            ? entry.actorEmail!
            : 'Sistem';
    final meta = entry.meta.isEmpty ? '' : jsonEncode(entry.meta);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _iconFor(entry.action),
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _labelFor(entry.action),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  formatDateTime(entry.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('Oleh: $actor', style: theme.textTheme.bodySmall),
            Text(
              'Target: ${entry.targetType} · ${_shortId(entry.targetId)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (meta.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _shortId(String value) {
    if (value.length <= 16) {
      return value;
    }
    return '${value.substring(0, 8)}…${value.substring(value.length - 4)}';
  }

  String _labelFor(String action) {
    return switch (action) {
      'auth.login' => 'Login berhasil',
      'auth.login_failed' => 'Login gagal',
      'auth.logout' => 'Logout',
      'auth.logout_all' => 'Logout semua perangkat',
      'auth.password_changed' => 'Password diganti',
      'auth.refresh_reuse' => 'Refresh token dipakai ulang',
      'auth.device_revoked' => 'Perangkat dicabut',
      'auth.bootstrap_admin' => 'Admin awal dibuat',
      'admin.user_created' => 'User dibuat',
      'admin.user_updated' => 'User diperbarui',
      'admin.user_password_reset' => 'Password user direset',
      _ => action,
    };
  }

  IconData _iconFor(String action) {
    if (action.startsWith('auth.login')) {
      return Icons.login_outlined;
    }
    if (action.startsWith('auth.logout')) {
      return Icons.logout_outlined;
    }
    if (action.contains('password')) {
      return Icons.key_outlined;
    }
    if (action.contains('user_created')) {
      return Icons.person_add_alt_1_outlined;
    }
    if (action.contains('user_updated')) {
      return Icons.manage_accounts_outlined;
    }
    return Icons.history;
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
