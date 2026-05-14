import 'package:calc_master/core/models/check_in_snapshot.dart';

class CheckInService {
  CheckInSnapshot checkIn(CheckInSnapshot current, DateTime now) {
    final last = current.lastCheckInDate;
    if (last != null && _sameDay(last, now)) {
      return current;
    }

    final nextStreak = last != null && now.difference(last).inDays == 1
        ? current.currentStreak + 1
        : 1;
    return CheckInSnapshot(
      currentStreak: nextStreak,
      lastCheckInDate: now,
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
