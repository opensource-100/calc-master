import 'package:calc_master/core/models/achievement_snapshot.dart';
import 'package:calc_master/core/models/check_in_snapshot.dart';

abstract class AchievementRepository {
  Future<AchievementSnapshot> loadAchievements();
  Future<CheckInSnapshot> loadCheckIn();
}
