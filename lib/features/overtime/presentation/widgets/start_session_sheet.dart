import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../../../app/routing/route_names.dart';
import '../controllers/active_session_controller.dart';

Future<void> showAddOvertimeOptions(BuildContext context, WidgetRef ref) async {
  final String? choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_calendar_rounded),
              title: const Text('Catat manual'),
              subtitle: const Text('Isi tanggal dan jam lembur sendiri'),
              onTap: () => Navigator.of(sheetContext).pop('manual'),
            ),
            ListTile(
              leading: const Icon(Icons.play_circle_outline_rounded),
              title: const Text('Mulai lembur sekarang'),
              subtitle: const Text('Waktu mulai dan selesai dicatat otomatis'),
              onTap: () => Navigator.of(sheetContext).pop('now'),
            ),
          ],
        ),
      );
    },
  );

  if (!context.mounted) {
    return;
  }
  if (choice == 'manual') {
    final Object? result = await Navigator.of(context)
        .pushNamed(RouteNames.addOvertime);
    if (result == true) {
      notifyOvertimeDataChanged(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan lembur sudah disimpan.')),
        );
      }
    }
  } else if (choice == 'now') {
    await _startSessionFlow(context, ref);
  }
}

Future<void> _startSessionFlow(BuildContext context, WidgetRef ref) async {
  final String? description = await _showDescriptionDialog(context);
  if (description == null || !context.mounted) {
    return;
  }
  final String? error = await ref
      .read(activeSessionControllerProvider.notifier)
      .start(description);
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        error ?? 'Lembur dimulai. Tekan Selesai kalau sudah beres.',
      ),
    ),
  );
}

Future<String?> _showDescriptionDialog(BuildContext context) {
  final TextEditingController controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) {
      String? errorText;
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: const Text('Mulai lembur'),
            content: TextField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Kebutuhan lembur',
                hintText: 'Misalnya, antar Ibu Erica ke kantor',
                errorText: errorText,
              ),
              onSubmitted: (String value) {
                if (value.trim().isEmpty) {
                  setState(() => errorText = 'Tulis kebutuhan lemburnya dulu.');
                  return;
                }
                Navigator.of(dialogContext).pop(value.trim());
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (controller.text.trim().isEmpty) {
                    setState(
                      () => errorText = 'Tulis kebutuhan lemburnya dulu.',
                    );
                    return;
                  }
                  Navigator.of(dialogContext).pop(controller.text.trim());
                },
                child: const Text('Mulai'),
              ),
            ],
          );
        },
      );
    },
  );
}
