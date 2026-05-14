import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Local SQLite database wrapper for Calc Master.
///
/// Replaces the Prisma/MySQL backend with a local database
/// for the open-source standalone version.
class LocalDatabase {
  static const _dbName = 'calc_master.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE parent_accounts (
        id TEXT PRIMARY KEY,
        display_name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        active_profile_id TEXT,
        auth_provider TEXT NOT NULL DEFAULT 'local',
        agc_uid TEXT UNIQUE,
        email TEXT,
        avatar_url TEXT,
        phone_number TEXT,
        last_login_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE child_profiles (
        id TEXT PRIMARY KEY,
        parent_account_id TEXT NOT NULL,
        display_name TEXT NOT NULL,
        base_grade_level TEXT NOT NULL,
        avatar_index INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parent_account_id) REFERENCES parent_accounts(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE practice_sessions (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        mode TEXT NOT NULL,
        title TEXT,
        subtitle TEXT,
        stars INTEGER,
        attempt_details_json TEXT,
        score INTEGER NOT NULL,
        accuracy REAL NOT NULL,
        average_seconds REAL NOT NULL,
        total_count INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE wrong_questions (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        practice_session_id TEXT,
        mode TEXT NOT NULL,
        expression TEXT NOT NULL,
        user_answer TEXT NOT NULL,
        correct_answer TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id),
        FOREIGN KEY (practice_session_id) REFERENCES practice_sessions(id)
      )
    ''');

    await db.execute(
        'CREATE INDEX wrong_questions_profile_created_at_idx ON wrong_questions(profile_id, created_at)');
    await db.execute(
        'CREATE INDEX wrong_questions_profile_mode_idx ON wrong_questions(profile_id, mode)');

    await db.execute('''
      CREATE TABLE daily_checkins (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        checkin_date TEXT NOT NULL,
        streak_days INTEGER NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id),
        UNIQUE(profile_id, checkin_date)
      )
    ''');

    await db.execute('''
      CREATE TABLE achievement_snapshots (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        total_solved INTEGER NOT NULL,
        best_streak INTEGER NOT NULL,
        latest_achievement TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE today_recommendations (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        mode TEXT NOT NULL,
        recommended_question_count INTEGER NOT NULL,
        pending_label TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE profile_experience (
        profile_id TEXT PRIMARY KEY,
        total_experience INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE experience_ledger (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        source_type TEXT NOT NULL,
        source_id TEXT NOT NULL,
        experience_delta INTEGER NOT NULL,
        context_json TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id),
        UNIQUE(profile_id, source_type, source_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE profile_stats (
        profile_id TEXT PRIMARY KEY,
        total_questions INTEGER NOT NULL DEFAULT 0,
        total_levels_completed INTEGER NOT NULL DEFAULT 0,
        total_play_time_seconds INTEGER NOT NULL DEFAULT 0,
        current_streak_days INTEGER NOT NULL DEFAULT 0,
        longest_streak_days INTEGER NOT NULL DEFAULT 0,
        last_practice_date TEXT,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE profile_level_progress (
        profile_id TEXT NOT NULL,
        level_id TEXT NOT NULL,
        stars INTEGER NOT NULL DEFAULT 0,
        best_accuracy REAL,
        best_time_seconds INTEGER,
        best_streak INTEGER,
        max_streak INTEGER,
        completed_at TEXT,
        attempt_count INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (profile_id, level_id),
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id),
        FOREIGN KEY (level_id) REFERENCES level_configs(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE profile_chapter_progress (
        profile_id TEXT NOT NULL,
        chapter_id INTEGER NOT NULL,
        total_stars INTEGER NOT NULL DEFAULT 0,
        completed_levels INTEGER NOT NULL DEFAULT 0,
        unlocked_at TEXT,
        PRIMARY KEY (profile_id, chapter_id),
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE achievement_configs (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        icon TEXT,
        trigger_event TEXT NOT NULL,
        conditions_json TEXT NOT NULL,
        rewards_json TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE achievement_presentations (
        achievement_id TEXT PRIMARY KEY,
        section_id TEXT NOT NULL,
        section_title TEXT NOT NULL,
        section_order INTEGER NOT NULL,
        card_order INTEGER NOT NULL,
        display_name TEXT NOT NULL,
        display_subtitle TEXT NOT NULL,
        icon_name TEXT NOT NULL,
        reward_text TEXT NOT NULL,
        major_card_title TEXT NOT NULL,
        major_card_subtitle TEXT NOT NULL,
        major_reward_text TEXT NOT NULL,
        major_badge_text TEXT,
        major_style TEXT NOT NULL,
        is_major_candidate INTEGER NOT NULL DEFAULT 0,
        is_hidden_until_unlocked INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (achievement_id) REFERENCES achievement_configs(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE profile_achievements (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        achievement_id TEXT NOT NULL,
        unlocked_at TEXT NOT NULL,
        context_snapshot TEXT,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id),
        FOREIGN KEY (achievement_id) REFERENCES achievement_configs(id),
        UNIQUE(profile_id, achievement_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE level_configs (
        id TEXT PRIMARY KEY,
        chapter_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        questions INTEGER NOT NULL,
        conditions_json TEXT,
        star_rules_json TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE level_sessions (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL,
        level_id TEXT NOT NULL,
        questions_json TEXT NOT NULL,
        created_at TEXT NOT NULL,
        expires_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id),
        FOREIGN KEY (level_id) REFERENCES level_configs(id)
      )
    ''');

    // Feedback is optional for open-source, but include it
    await db.execute('''
      CREATE TABLE feedback_submissions (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL,
        profile_id TEXT NOT NULL,
        content TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (account_id) REFERENCES parent_accounts(id),
        FOREIGN KEY (profile_id) REFERENCES child_profiles(id)
      )
    ''');

    await db.execute(
        'CREATE INDEX feedback_submissions_account_created_at_idx ON feedback_submissions(account_id, created_at)');
    await db.execute(
        'CREATE INDEX feedback_submissions_profile_created_at_idx ON feedback_submissions(profile_id, created_at)');
  }
}
