/// 签到状态数据模型（对应后端 CheckInStatus）
class CheckInStatus {
  const CheckInStatus({
    required this.profileId,
    required this.todayCheckedIn,
    required this.currentStreak,
    required this.checkedInDates,
  });

  final String profileId;
  final bool todayCheckedIn;
  final int currentStreak;
  final List<DateTime> checkedInDates;

  factory CheckInStatus.fromJson(Map<String, dynamic> json) {
    final dates = (json['checkedInDates'] as List<dynamic>?) ?? [];
    return CheckInStatus(
      profileId: json['profileId'] as String,
      todayCheckedIn: json['todayCheckedIn'] as bool,
      currentStreak: json['currentStreak'] as int,
      checkedInDates: dates
          .map((d) => DateTime.parse(d as String))
          .map((dt) => DateTime(dt.year, dt.month, dt.day))
          .toList(),
    );
  }
}

/// 签到数据响应（对应后端 GET /checkin/data）
class CheckInData {
  const CheckInData({
    required this.status,
    required this.history,
  });

  final CheckInStatus status;
  final List<DateTime> history;

  factory CheckInData.fromJson(Map<String, dynamic> json) {
    final status = CheckInStatus.fromJson(json['status'] as Map<String, dynamic>);
    final dates = (json['history'] as List<dynamic>?) ?? [];
    return CheckInData(
      status: status,
      history: dates
          .map((d) => DateTime.parse(d as String))
          .map((dt) => DateTime(dt.year, dt.month, dt.day))
          .toList(),
    );
  }
}
