import 'package:calc_master/core/services/checkin_service.dart' as core;
import 'package:calc_master/core/storage/local_database.dart';
import 'package:flutter/material.dart';

/// 签到日历数据模型（UI 层适配）
class CheckInCalendarData {
  const CheckInCalendarData({
    required this.profileId,
    required this.currentStreak,
    required this.checkedInDates,
    required this.todayCheckedIn,
  });

  final String profileId;
  final int currentStreak;
  final Set<DateTime> checkedInDates;
  final bool todayCheckedIn;

  CheckInCalendarData copyWith({
    String? profileId,
    int? currentStreak,
    Set<DateTime>? checkedInDates,
    bool? todayCheckedIn,
  }) {
    return CheckInCalendarData(
      profileId: profileId ?? this.profileId,
      currentStreak: currentStreak ?? this.currentStreak,
      checkedInDates: checkedInDates ?? this.checkedInDates,
      todayCheckedIn: todayCheckedIn ?? this.todayCheckedIn,
    );
  }
}

/// 签到日历服务 -- uses local CheckInService.
class CheckInCalendarService {
  CheckInCalendarService({
    required this.profileId,
    required LocalDatabase db,
  }) : _localService = core.CheckInService(db);

  final String profileId;
  final core.CheckInService _localService;

  /// 获取签到数据
  Future<CheckInCalendarData> getCheckInData() async {
    final data = await _localService.getCheckInStatus(profileId);
    return CheckInCalendarData(
      profileId: data['profileId'] as String,
      currentStreak: data['currentStreak'] as int,
      checkedInDates: (data['checkedInDates'] as List)
          .map((d) => DateTime.parse(d as String))
          .toSet(),
      todayCheckedIn: data['todayCheckedIn'] as bool,
    );
  }

  /// 完成练习后自动签到
  Future<CheckInCalendarData> completePractice() async {
    await _localService.completePractice(profileId);
    return getCheckInData();
  }
}

/// 签到日历对话框
class CheckInCalendarDialog extends StatelessWidget {
  const CheckInCalendarDialog({
    super.key,
    required this.data,
  });

  final CheckInCalendarData data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();

    // 生成当前月的日期
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final startWeekday = firstDayOfMonth.weekday; // 1=周一，7=周日
    final daysInMonth = lastDayOfMonth.day;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${now.year}年${now.month}月',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 签到状态
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: data.todayCheckedIn
                    ? colors.primaryContainer
                    : colors.tertiaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    data.todayCheckedIn
                        ? Icons.check_circle_rounded
                        : Icons.info_outline_rounded,
                    color: data.todayCheckedIn
                        ? colors.onPrimaryContainer
                        : colors.onTertiaryContainer,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.todayCheckedIn ? '今日已签到' : '今日未签到',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: data.todayCheckedIn
                                        ? colors.onPrimaryContainer
                                        : colors.onTertiaryContainer,
                                  ),
                        ),
                        Text(
                          '连续签到 ${data.currentStreak} 天',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: data.todayCheckedIn
                                        ? colors.onPrimaryContainer
                                        : colors.onTertiaryContainer,
                                  ),
                        ),
                        if (!data.todayCheckedIn) ...[
                          const SizedBox(height: 4),
                          Text(
                            '完成任意练习后自动签到',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: colors.onTertiaryContainer,
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 日历头部（星期）
            Row(
              children: ['一', '二', '三', '四', '五', '六', '日']
                  .map(
                    (day) => Expanded(
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.outline,
                            ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),

            // 日历网格
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: 42, // 6 行 x 7 列
              itemBuilder: (context, index) {
                // 计算空白格子（月初之前的空位）
                if (index < startWeekday - 1) {
                  return const SizedBox.shrink();
                }

                // 计算日期
                final day = index - startWeekday + 2;
                if (day > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date = DateTime(now.year, now.month, day);
                final isToday = day == now.day;
                final isCheckedIn = data.checkedInDates.any(
                  (d) =>
                      d.year == date.year &&
                      d.month == date.month &&
                      d.day == date.day,
                );

                return Container(
                  decoration: BoxDecoration(
                    color: isCheckedIn
                        ? colors.primary
                        : isToday
                            ? colors.primaryContainer
                            : null,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isToday
                          ? colors.primary
                          : isCheckedIn
                              ? colors.primary
                              : colors.outlineVariant,
                      width: isCheckedIn || isToday ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: isCheckedIn
                            ? colors.onPrimary
                            : isToday
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                        fontWeight: isToday ? FontWeight.bold : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
