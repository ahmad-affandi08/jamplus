import '../value_objects/money.dart';

class OvertimeSummary {
  const OvertimeSummary({
    required this.actualMinutes,
    required this.paidMinutes,
    required this.unpaidMinutes,
    required this.totalAmount,
  });

  final int actualMinutes;
  final int paidMinutes;
  final int unpaidMinutes;
  final Money totalAmount;

  bool get hasUnpaidTime => unpaidMinutes > 0;

  static const OvertimeSummary zero = OvertimeSummary(
    actualMinutes: 0,
    paidMinutes: 0,
    unpaidMinutes: 0,
    totalAmount: Money.zero,
  );
}
