import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/routing/route_names.dart';
import '../controllers/active_session_controller.dart';

Future<void> finishActiveOvertimeSession(
  BuildContext context,
  WidgetRef ref,
) async {
  final Object? result = await Navigator.of(context)
      .pushNamed(RouteNames.finishOvertime);
  if (result != true) {
    return;
  }
  await ref.read(activeSessionControllerProvider.notifier).cancel();
  notifyOvertimeDataChanged(ref);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lembur selesai, catatan tersimpan.')),
    );
  }
}

Future<void> cancelActiveOvertimeSession(
  BuildContext context,
  WidgetRef ref,
) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Batalkan lembur ini?'),
        content: const Text(
          'Waktu yang sudah berjalan tidak akan disimpan sebagai catatan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Batalkan'),
          ),
        ],
      );
    },
  );
  if (confirmed != true) {
    return;
  }
  await ref.read(activeSessionControllerProvider.notifier).cancel();
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Lembur dibatalkan.')));
  }
}
