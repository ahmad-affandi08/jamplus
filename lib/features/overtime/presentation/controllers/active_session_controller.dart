import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../application/use_cases/cancel_overtime_session.dart';
import '../../application/use_cases/get_active_overtime_session.dart';
import '../../application/use_cases/start_overtime_session.dart';
import '../../domain/entities/active_overtime_session.dart';

final StateNotifierProvider<
  ActiveSessionController,
  AsyncValue<ActiveOvertimeSession?>
>
activeSessionControllerProvider =
    StateNotifierProvider<
      ActiveSessionController,
      AsyncValue<ActiveOvertimeSession?>
    >((Ref ref) {
      return ActiveSessionController(
        getActiveSession: ref.watch(getActiveOvertimeSessionProvider),
        startSession: ref.watch(startOvertimeSessionProvider),
        cancelSession: ref.watch(cancelOvertimeSessionProvider),
      );
    });

class ActiveSessionController
    extends StateNotifier<AsyncValue<ActiveOvertimeSession?>> {
  ActiveSessionController({
    required GetActiveOvertimeSession getActiveSession,
    required StartOvertimeSession startSession,
    required CancelOvertimeSession cancelSession,
  }) : _getActiveSession = getActiveSession,
       _startSession = startSession,
       _cancelSession = cancelSession,
       super(const AsyncValue.loading()) {
    unawaited(_load());
  }

  final GetActiveOvertimeSession _getActiveSession;
  final StartOvertimeSession _startSession;
  final CancelOvertimeSession _cancelSession;

  Future<void> _load() async {
    state = await AsyncValue.guard(_getActiveSession.call);
  }

  Future<String?> start(String description) async {
    try {
      final ActiveOvertimeSession session = await _startSession(description);
      if (mounted) {
        state = AsyncValue.data(session);
      }
      return null;
    } catch (error) {
      return error is StateError
          ? error.message
          : 'Lembur belum berhasil dimulai.';
    }
  }

  Future<void> cancel() async {
    await _cancelSession();
    if (mounted) {
      state = const AsyncValue.data(null);
    }
  }
}
