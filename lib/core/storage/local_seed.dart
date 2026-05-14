import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

/// Seeds initial data into the local database on first run.
class LocalSeed {
  /// Run seed data for the given database.
  /// Safe to call multiple times -- uses INSERT OR IGNORE / upsert logic.
  static Future<void> seed(Database db) async {
    await _seedParentAccount(db);
    await _seedAchievementConfigs(db);
    await _seedAchievementPresentations(db);
  }

  static Future<void> _seedParentAccount(Database db) async {
    final now = DateTime.now().toIso8601String();
    await db.insert(
      'parent_accounts',
      {
        'id': 'local-user',
        'display_name': '本地用户',
        'created_at': now,
        'auth_provider': 'local',
        'agc_uid': 'local-user',
        'last_login_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  static Future<void> _seedAchievementConfigs(Database db) async {
    final rawData = await rootBundle.loadString(
        'assets/data/achievements/achievements.json');
    final List<dynamic> rules = jsonDecode(rawData) as List<dynamic>;

    final now = DateTime.now().toIso8601String();
    for (final rule in rules) {
      final r = rule as Map<String, dynamic>;
      await db.insert(
        'achievement_configs',
        {
          'id': r['id'],
          'category': r['category'],
          'name': r['name'],
          'description': r['description'],
          'icon': r['icon'],
          'trigger_event': r['trigger'],
          'conditions_json': jsonEncode(r['conditions']),
          'rewards_json': jsonEncode(r['rewards']),
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  static Future<void> _seedAchievementPresentations(Database db) async {
    final rawData = await rootBundle.loadString(
        'assets/data/achievements/achievement-presentations.json');
    final List<dynamic> presentations = jsonDecode(rawData) as List<dynamic>;

    for (final p in presentations) {
      final record = p as Map<String, dynamic>;
      await db.insert(
        'achievement_presentations',
        {
          'achievement_id': record['achievementId'],
          'section_id': record['sectionId'],
          'section_title': record['sectionTitle'],
          'section_order': record['sectionOrder'],
          'card_order': record['cardOrder'],
          'display_name': record['displayName'],
          'display_subtitle': record['displaySubtitle'],
          'icon_name': record['iconName'],
          'reward_text': record['rewardText'],
          'major_card_title': record['majorCardTitle'],
          'major_card_subtitle': record['majorCardSubtitle'],
          'major_reward_text': record['majorRewardText'],
          'major_badge_text': record['majorBadgeText'],
          'major_style': record['majorStyle'],
          'is_major_candidate': record['isMajorCandidate'] ? 1 : 0,
          'is_hidden_until_unlocked': record['isHiddenUntilUnlocked'] ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}
