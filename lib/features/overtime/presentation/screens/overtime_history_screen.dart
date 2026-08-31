import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/routing/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/formatting/date_time_formatter.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_illustration.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/month_picker.dart';
import '../../../../shared/presentation/app_shell.dart';
import '../../domain/entities/overtime_entry.dart';
import '../controllers/overtime_history_controller.dart';
import '../widgets/overtime_card.dart';

class OvertimeHistoryScreen extends ConsumerWidget {
  const OvertimeHistoryScreen({super.key});

  Map<DateTime, List<OvertimeEntry>> _groupByDate(List<OvertimeEntry> entries) {
    final Map<DateTime, List<OvertimeEntry>> grouped = {};
    for (final OvertimeEntry entry in entries) {
      final DateTime key = DateTime(
        entry.startAt.year,
        entry.startAt.month,
        entry.startAt.day,
      );
      grouped.putIfAbsent(key, () => []).add(entry);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<OvertimeEntry>> historyAsync = ref.watch(
      overtimeHistoryProvider,
    );
    final DateTime selectedMonth = ref.watch(selectedHistoryMonthProvider);

    return AppShellScaffold(
      title: 'Riwayat',
      actions: [
        IconButton(
          tooltip: 'Pengaturan',
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => Navigator.of(context).pushNamed(RouteNames.settings),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SearchField(),
          const SizedBox(height: AppSpacing.sm),
          MonthPicker(
            selectedMonth: selectedMonth,
            clock: ref.watch(appClockProvider),
            onChanged: (DateTime month) {
              ref.read(selectedHistoryMonthProvider.notifier).state = month;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          historyAsync.when(
            loading: () => const AppSkeletonList(itemCount: 4),
            error: (Object error, StackTrace stackTrace) => AppErrorState(
              message: 'Riwayat belum dapat dibuka. Coba muat ulang.',
              onRetry: () => ref.invalidate(overtimeHistoryProvider),
            ),
            data: (List<OvertimeEntry> entries) {
              if (entries.isEmpty) {
                final bool isSearching = ref
                    .watch(historySearchQueryProvider)
                    .trim()
                    .isNotEmpty;
                return AppEmptyState(
                  illustration: isSearching
                      ? AppIllustrationType.searchEmpty
                      : AppIllustrationType.emptyOvertime,
                  title: isSearching
                      ? 'Tidak ada catatan yang cocok'
                      : 'Belum ada catatan di bulan ini',
                  message: isSearching
                      ? 'Coba kata lain atau hapus beberapa filter.'
                      : 'Tambahkan waktu lembur pertama untuk melihat totalnya di sini.',
                  actionLabel: isSearching ? 'Bersihkan pencarian' : null,
                  onAction: isSearching
                      ? () =>
                            ref
                                    .read(historySearchQueryProvider.notifier)
                                    .state =
                                ''
                      : null,
                );
              }
              final grouped = _groupByDate(entries);
              final List<DateTime> dateKeys = grouped.keys.toList()
                ..sort((DateTime a, DateTime b) => b.compareTo(a));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final DateTime date in dateKeys) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        bottom: AppSpacing.sm,
                      ),
                      child: Text(
                        DateTimeFormatter.fullDate(date),
                        style: AppTypography.label(
                          context.appColors.textSecondary,
                        ),
                      ),
                    ),
                    for (final entry in grouped[date]!)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: OvertimeCard(entry: entry),
                      ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(historySearchQueryProvider.notifier).state = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari kebutuhan lembur...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _controller.clear();
                  _debounce?.cancel();
                  ref.read(historySearchQueryProvider.notifier).state = '';
                  setState(() {});
                },
              ),
      ),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }
}
