import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependencies.dart';
import '../../domain/entities/overtime_entry.dart';

final FutureProviderFamily<OvertimeEntry?, int> overtimeDetailProvider =
    FutureProvider.family<OvertimeEntry?, int>((Ref ref, int entryId) async {
      ref.watch(overtimeDataVersionProvider);
      final getDetail = ref.watch(getOvertimeDetailProvider);
      return getDetail(entryId);
    });
