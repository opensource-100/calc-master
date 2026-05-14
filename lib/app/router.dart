import 'package:calc_master/features/achievements/achievements_page.dart';
import 'package:calc_master/features/auth/login_page.dart';
import 'package:calc_master/features/home/home_page.dart';
import 'package:calc_master/features/level/level_select_page.dart';
import 'package:calc_master/features/profile/profile_gate_page.dart';
import 'package:go_router/go_router.dart';

GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/profiles',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/profiles',
        builder: (context, state) => const ProfileGatePage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          final tab = state.uri.queryParameters['tab'];
          final initialSelectedIndex = switch (tab) {
            'practice' => 1,
            'parent' => 2,
            'profile' => 3,
            _ => 0,
          };
          return HomePage(initialSelectedIndex: initialSelectedIndex);
        },
      ),
      GoRoute(
        path: '/level-select',
        builder: (context, state) {
          final chapterId = int.parse(state.uri.queryParameters['chapterId'] ?? '1');
          final profileId = state.uri.queryParameters['profileId'] ?? '';
          return LevelSelectPage(
            chapterId: chapterId,
            profileId: profileId,
          );
        },
      ),
      GoRoute(
        path: '/achievements',
        builder: (context, state) => const AchievementsPage(),
      ),
    ],
  );
}
