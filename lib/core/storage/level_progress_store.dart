import 'package:flutter/foundation.dart';
import '../models/level_progress.dart';

/// 关卡进度存储
class LevelProgressStore extends ChangeNotifier {
  final Map<String, Map<String, LevelProgress>> _progress = {};
  // chapterId -> levelId -> progress

  /// 获取关卡进度
  LevelProgress? getProgress(String chapterId, String levelId) {
    return _progress[chapterId]?[levelId];
  }

  /// 获取章节所有关卡进度
  List<LevelProgress> getChapterProgress(String chapterId) {
    return _progress[chapterId]?.values.toList() ?? [];
  }

  /// 更新关卡进度
  void updateProgress(String chapterId, String levelId, LevelProgress progress) {
    _progress.putIfAbsent(chapterId, () => {});
    _progress[chapterId]![levelId] = progress;
    notifyListeners();
  }

  /// 批量更新进度
  void updateAllProgress(Map<String, Map<String, LevelProgress>> progress) {
    _progress.addAll(progress);
    notifyListeners();
  }

  /// 获取章节总星星数
  int getChapterStars(String chapterId) {
    final chapterProgress = _progress[chapterId];
    if (chapterProgress == null) return 0;
    return chapterProgress.values.fold(0, (sum, p) => sum + p.stars);
  }

  /// 获取所有章节进度
  Map<String, Map<String, LevelProgress>> getAllProgress() {
    return _progress;
  }

  /// 检查关卡是否解锁
  bool isLevelUnlocked(String chapterId, String levelId, int index) {
    // 第一关始终解锁
    if (index == 0) return true;

    // 检查前一关是否完成
    final levels = _progress[chapterId];
    if (levels == null) return index == 0;

    // 获取前一关的 ID（假设 ID 格式为 ch1-l1, ch1-l2...）
    final prevLevelId = '${chapterId.split('-')[0]}-l$index';
    final prevProgress = levels[prevLevelId];
    return prevProgress != null && prevProgress.isCompleted;
  }

  /// 清除缓存
  void clear() {
    _progress.clear();
    notifyListeners();
  }
}

/// 成就存储
class AchievementStore extends ChangeNotifier {
  final Map<String, bool> _unlockedAchievements = {};
  List<dynamic> _achievementCategories = [];

  /// 是否已解锁
  bool isUnlocked(String achievementId) {
    return _unlockedAchievements[achievementId] ?? false;
  }

  /// 获取已解锁的成就 ID 列表
  List<String> getUnlockedIds() {
    return _unlockedAchievements.keys.where((k) => _unlockedAchievements[k]!).toList();
  }

  /// 解锁成就
  void unlockAchievement(String achievementId) {
    _unlockedAchievements[achievementId] = true;
    notifyListeners();
  }

  /// 批量解锁成就
  void unlockAchievements(List<String> achievementIds) {
    for (final id in achievementIds) {
      _unlockedAchievements[id] = true;
    }
    notifyListeners();
  }

  /// 设置成就分类数据
  void setCategories(List<dynamic> categories) {
    _achievementCategories = categories;
    notifyListeners();
  }

  /// 获取成就分类数据
  List<dynamic> getCategories() {
    return _achievementCategories;
  }

  /// 清除缓存
  void clear() {
    _unlockedAchievements.clear();
    _achievementCategories = [];
    notifyListeners();
  }
}
