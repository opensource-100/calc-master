class FreePracticeResultFormatter {
  static int accuracyPercent(int correctCount, int totalCount) {
    if (totalCount == 0) return 0;
    return ((correctCount / totalCount) * 100).round();
  }

  static double totalTimeSeconds(int averageElapsedMs, int totalCount) {
    return averageElapsedMs * totalCount / 1000;
  }

  static String headline(int accuracyPercent) {
    if (accuracyPercent >= 95) return '状态很好';
    if (accuracyPercent >= 80) return '继续加油';
    return '这组先热身';
  }

  static String subhead(int accuracyPercent) {
    if (accuracyPercent >= 95) {
      return '准确率很稳，继续保持这个节奏。';
    }
    if (accuracyPercent >= 80) {
      return '整体发挥不错，再来一组会更顺。';
    }
    return '先把节奏找回来，再来一组会更稳。';
  }
}
