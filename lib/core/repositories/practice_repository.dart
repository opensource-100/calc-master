import 'package:calc_master/core/models/experience_summary.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/models/unlocked_achievement.dart';

class PracticeSaveResponse {
  const PracticeSaveResponse({
    required this.unlockedAchievements,
    this.experience,
  });

  final List<UnlockedAchievement> unlockedAchievements;
  final ExperienceSummary? experience;
}

abstract class PracticeRepository {
  Future<List<PracticeResult>> loadHistory(String profileId);
  Future<PracticeResult?> loadResultDetail(String profileId, String resultId);
  Future<PracticeSaveResponse> saveResult(String profileId, PracticeResult result);
}
