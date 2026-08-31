import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/active_overtime_session.dart';
import 'active_session_actions.dart';

class ActiveSessionBanner extends ConsumerStatefulWidget {
  const ActiveSessionBanner({super.key, required this.session});

  final ActiveOvertimeSession session;

  @override
  ConsumerState<ActiveSessionBanner> createState() =>
      _ActiveSessionBannerState();
}

class _ActiveSessionBannerState extends ConsumerState<ActiveSessionBanner> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateElapsed();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateElapsed(),
    );
  }

  void _updateElapsed() {
    final DateTime now = ref.read(appClockProvider).now();
    final Duration elapsed = now.difference(widget.session.startAt);
    if (mounted) {
      setState(() => _elapsed = elapsed.isNegative ? Duration.zero : elapsed);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatElapsed(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Card(
      color: colors.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule_rounded, color: colors.primary, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Lembur sedang berjalan',
                  style: AppTypography.label(colors.primary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.session.description,
              style: AppTypography.title(colors.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _formatElapsed(_elapsed),
              style: AppTypography.displayAmount(colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => finishActiveOvertimeSession(context, ref),
                    child: const Text('Selesai'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => cancelActiveOvertimeSession(context, ref),
                    child: const Text('Batalkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
