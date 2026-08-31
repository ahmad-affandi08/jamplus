class OvertimeFormArgs {
  const OvertimeFormArgs({this.entryId, this.fromActiveSession = false});

  final int? entryId;
  final bool fromActiveSession;

  @override
  bool operator ==(Object other) {
    return other is OvertimeFormArgs &&
        other.entryId == entryId &&
        other.fromActiveSession == fromActiveSession;
  }

  @override
  int get hashCode => Object.hash(entryId, fromActiveSession);
}
