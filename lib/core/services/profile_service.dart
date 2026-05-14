import 'dart:math';

/// Profile-related utility functions.
/// Ported from backend/src/routes/home.routes.ts and profile.routes.ts
class ProfileService {
  /// Calculates the current grade level based on base grade and enrollment year.
  static String calculateCurrentGradeLevel(
    String baseGradeLevel,
    String createdAt,
  ) {
    final baseLevel = int.tryParse(baseGradeLevel.replaceAll('grade', ''));
    if (baseLevel == null) return 'grade1';

    final createdDate = DateTime.parse(createdAt);
    final now = DateTime.now();
    final enrollmentYear =
        createdDate.month < 8 ? createdDate.year : createdDate.year + 1;
    final currentSchoolYear =
        now.month < 8 ? now.year - 1 : now.year;
    final yearsSinceEnrollment = max(0, currentSchoolYear - enrollmentYear + 1);

    return 'grade${min(12, baseLevel + yearsSinceEnrollment)}';
  }

  /// Parses a level ID into chapter and level numbers.
  static ({int chapter, int level}) parseLevelId(String levelId) {
    final match = RegExp(r'^ch(\d+)-l(\d+)$').firstMatch(levelId);
    if (match != null) {
      return (
        chapter: int.parse(match.group(1)!),
        level: int.parse(match.group(2)!)
      );
    }
    return (chapter: 0x7FFFFFFFFFFFFFFF, level: 0x7FFFFFFFFFFFFFFF);
  }

  /// Compares two level IDs for sorting.
  static int compareLevelIds(String left, String right) {
    final leftParts = parseLevelId(left);
    final rightParts = parseLevelId(right);
    return leftParts.chapter.compareTo(rightParts.chapter) != 0
        ? leftParts.chapter.compareTo(rightParts.chapter)
        : leftParts.level.compareTo(rightParts.level);
  }

  /// Classifies a weak point based on expression.
  static String classifyWeakPoint(String expression) {
    if (expression.contains('×') || expression.contains('*')) {
      return '乘法计算';
    }
    if (expression.contains('÷') || expression.contains('/')) {
      return '除法计算';
    }
    if (expression.contains('+')) {
      return '加法计算';
    }
    if (expression.contains('-')) {
      return '减法计算';
    }
    return '综合运算';
  }

  /// Classifies wrong notebook title based on expression.
  static String classifyWrongNotebookTitle(String expression) {
    if (expression.contains('×') || expression.contains('*')) {
      return '乘法练习';
    }
    if (expression.contains('÷') || expression.contains('/')) {
      return '除法练习';
    }
    if (expression.contains('-') || expression.contains('－')) {
      return '减法练习';
    }
    if (expression.contains('+') || expression.contains('＋')) {
      return '加法练习';
    }
    return '综合练习';
  }

  /// Builds next action suggestions based on weak points and streak.
  static List<String> buildNextActions(
    List<String> weakPoints,
    int currentStreakDays,
  ) {
    final actions = <String>[];
    if (weakPoints.isNotEmpty) {
      actions.add('优先复习${weakPoints[0]}相关题目');
    }
    actions.add(
      currentStreakDays >= 7
          ? '保持连续签到节奏'
          : '继续完成每日练习，拉长签到记录',
    );
    return actions;
  }
}
