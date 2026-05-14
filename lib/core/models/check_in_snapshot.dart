class CheckInSnapshot {
  const CheckInSnapshot({
    required this.currentStreak,
    required this.lastCheckInDate,
  });

  final int currentStreak;
  final DateTime? lastCheckInDate;
}
