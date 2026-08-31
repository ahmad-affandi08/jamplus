import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/routing/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/currency_formatter.dart';
import '../../../../core/formatting/date_time_formatter.dart';
import '../../../../core/formatting/duration_formatter.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../domain/entities/overtime_entry.dart';
import '../controllers/overtime_detail_controller.dart';
import '../widgets/overtime_segment_tile.dart';

Future<void> _navigateToEdit(
  BuildContext context,
  WidgetRef ref,
  int entryId,
) async {
  final Object? result = await Navigator.of(context)
      .pushNamed(RouteNames.editOvertime, arguments: entryId);
  if (result != true) {
    return;
  }
  notifyOvertimeDataChanged(ref);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perubahan lembur sudah disimpan.')),
    );
  }
}

class OvertimeDetailScreen extends ConsumerWidget {
  const OvertimeDetailScreen({super.key, required this.entryId});

  final int entryId;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Hapus catatan ini?'),
          content: const Text(
            'Catatan yang sudah dihapus tidak dapat dikembalikan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(deleteOvertimeProvider)(entryId);
      notifyOvertimeDataChanged(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan lembur sudah dihapus.')),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan belum berhasil dihapus.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<OvertimeEntry?> entryAsync = ref.watch(
      overtimeDetailProvider(entryId),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail lembur'),
        actions: [
          entryAsync.maybeWhen(
            data: (OvertimeEntry? entry) => entry == null
                ? const SizedBox.shrink()
                : PopupMenuButton<String>(
                    onSelected: (String value) async {
                      if (value == 'edit') {
                        await _navigateToEdit(context, ref, entryId);
                      } else if (value == 'delete') {
                        await _confirmDelete(context, ref);
                      }
                    },
                    itemBuilder: (BuildContext context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: entryAsync.when(
        loading: () => const Center(child: AppLoadingIndicator(size: 32)),
        error: (Object error, StackTrace stackTrace) => AppErrorState(
          message: 'Detail lembur belum dapat dibuka. Coba muat ulang.',
          onRetry: () => ref.invalidate(overtimeDetailProvider(entryId)),
        ),
        data: (OvertimeEntry? entry) {
          if (entry == null) {
            return const AppErrorState(message: 'Catatan tidak ditemukan.');
          }
          return _DetailContent(entry: entry);
        },
      ),
    );
  }
}

class _DetailContent extends ConsumerWidget {
  const _DetailContent({required this.entry});

  final OvertimeEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.appColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontalPhone,
        AppSpacing.lg,
        AppSpacing.pageHorizontalPhone,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateTimeFormatter.fullDate(entry.startAt),
            style: AppTypography.bodySmall(colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            entry.description,
            style: AppTypography.headline(colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            DateTimeFormatter.timeRange(entry.startAt, entry.endAt),
            style: AppTypography.body(colors.textSecondary),
          ),
          if (entry.notes != null && entry.notes!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              entry.notes!,
              style: AppTypography.bodySmall(colors.textSecondary),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total upah',
                    style: AppTypography.bodySmall(colors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    CurrencyFormatter.rupiah(
                      entry.summary.totalAmount.amountRupiah,
                    ),
                    style: AppTypography.headline(colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${DurationFormatter.short(entry.summary.paidMinutes)} dibayar dari '
                    '${DurationFormatter.short(entry.summary.actualMinutes)} aktual',
                    style: AppTypography.bodySmall(colors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Rincian perhitungan',
            style: AppTypography.title(colors.textPrimary),
          ),
          const Divider(),
          for (final segment in entry.segments)
            OvertimeSegmentTile(segment: segment),
          const SizedBox(height: AppSpacing.lg),
          Text('Aturan tarif', style: AppTypography.title(colors.textPrimary)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Berlaku saat catatan dibuat',
            style: AppTypography.bodySmall(colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => _navigateToEdit(context, ref, entry.id!),
            child: const Text('Ubah'),
          ),
        ],
      ),
    );
  }
}
