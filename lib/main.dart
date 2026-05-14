import 'package:calc_master/app/app.dart';
import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/repositories/auth_protocol.dart';
import 'package:calc_master/core/repositories/local_auth_repository.dart';
import 'package:calc_master/core/repositories/local_home_repository.dart';
import 'package:calc_master/core/repositories/local_practice_repository.dart';
import 'package:calc_master/core/repositories/local_profile_repository.dart';
import 'package:calc_master/core/services/achievement_service.dart';
import 'package:calc_master/core/services/checkin_service.dart';
import 'package:calc_master/core/services/wrong_question_service.dart';
import 'package:calc_master/core/storage/active_profile_store.dart';
import 'package:calc_master/core/storage/local_database.dart';
import 'package:calc_master/core/storage/local_seed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local database and seed data.
  final db = LocalDatabase();
  await db.db;
  await LocalSeed.seed(await db.db);

  // Create shared services.
  final achievementService = AchievementService(db);
  final checkInService = CheckInService(db);
  final wrongQuestionService = WrongQuestionService(db);
  final activeProfileStore = createDefaultActiveProfileStore();

  // Create local repositories.
  final authRepo = LocalAuthRepositoryImpl(
    localAuth: LocalAuthRepository(),
  );
  final profileRepo = LocalProfileRepository(
    db: db,
    activeProfileStore: activeProfileStore,
  );
  final homeRepo = LocalHomeRepository(
    db: db,
    activeProfileStore: activeProfileStore,
  );
  final practiceRepo = LocalPracticeRepository(
    db: db,
    achievementService: achievementService,
    checkInService: checkInService,
    wrongQuestionService: wrongQuestionService,
  );

  runApp(
    ProviderScope(
      overrides: [
        localDatabaseProvider.overrideWithValue(db),
        activeProfileStoreProvider.overrideWithValue(activeProfileStore),
        authNotifierProvider.overrideWith(
          (ref) => AuthNotifier(authRepo),
        ),
        profileRepositoryProvider.overrideWithValue(profileRepo),
        homeRepositoryProvider.overrideWithValue(homeRepo),
        practiceRepositoryProvider.overrideWithValue(practiceRepo),
      ],
      child: const CalcMasterApp(),
    ),
  );
}
