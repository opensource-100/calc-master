import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/models/home_dashboard_data.dart';
import 'package:calc_master/core/repositories/home_repository.dart';
import 'package:calc_master/features/home/home_dashboard_page.dart';
import 'package:calc_master/features/home/widgets/check_in_calendar.dart';
import 'package:calc_master/features/growth/growth_report_page.dart';
import 'package:calc_master/features/parent/parent_assistant_page.dart';
import 'package:calc_master/features/practice/free_practice_page.dart';
import 'package:calc_master/features/practice/level_mode_page.dart';
import 'package:calc_master/features/practice/practice_hub_page.dart';
import 'package:calc_master/features/profile/profile_page.dart';
import 'package:calc_master/features/results/history_page.dart';
import 'package:calc_master/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    HomeRepository? homeRepository,
    this.initialSelectedIndex = 0,
  }) : _homeRepository = homeRepository;

  final HomeRepository? _homeRepository;
  final int initialSelectedIndex;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late int _selectedIndex;
  int _practiceRefreshTick = 0;
  Future<HomeDashboardData>? _dashboardFuture;
  String? _currentProfileId;
  CheckInCalendarService? _checkInService;
  bool? _todayCheckedIn;

  HomeRepository get _homeRepository =>
      widget._homeRepository ?? ref.read(homeRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSelectedIndex;
    Future<void>.microtask(() {
      ref.read(profileSessionProvider.notifier).initialize();
    });
    // 初始化签到服务
    _initCheckInService();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSelectedIndex != widget.initialSelectedIndex) {
      _selectedIndex = widget.initialSelectedIndex;
      if (_selectedIndex == 1) {
        _practiceRefreshTick++;
      }
    }
  }

  Future<void> _initCheckInService() async {
    final session = ref.read(profileSessionProvider);
    final profile = session.activeProfile;
    if (profile != null) {
      final db = ref.read(localDatabaseProvider);
      _checkInService =
          CheckInCalendarService(profileId: profile.profileId, db: db);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(checkInRefreshSignalProvider, (_, __) {
      final profileId = _currentProfileId;
      if (profileId == null) {
        return;
      }
      Future<void>.microtask(() async {
        setState(() {
          _dashboardFuture = _loadDashboard(profileId);
        });
        await _refreshCheckInStatus(profileId);
      });
    });

    final session = ref.watch(profileSessionProvider);
    final profile = session.activeProfile;

    if (session.isLoading && profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (profile == null && session.isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/profiles');
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentProfileId != profile.profileId || _dashboardFuture == null) {
      _activateProfile(profile.profileId);
    }

    final pages = <Widget>[
      KeyedSubtree(
        key: ValueKey('home-${profile.profileId}'),
        child: _buildHomeBody(),
      ),
      KeyedSubtree(
        key: ValueKey('practice-${profile.profileId}-$_practiceRefreshTick'),
        child: const PracticeHubPage(),
      ),
      ParentAssistantPage(),
      KeyedSubtree(
        key: ValueKey('profile-${profile.profileId}'),
        child: const ProfilePage(),
      ),
    ];

    return AppScaffold(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (value) {
        setState(() {
          _selectedIndex = value;
          if (value == 1) {
            _practiceRefreshTick++;
          }
        });
        final profileId = _currentProfileId;
        if (value == 0 && profileId != null) {
          Future<void>.microtask(() => _refreshCheckInStatus(profileId));
        }
      },
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
    );
  }

  Widget _buildHomeBody() {
    final session = ref.watch(profileSessionProvider);

    return FutureBuilder<HomeDashboardData>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('首页数据加载失败'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _refreshDashboard,
                  child: const Text('重新加载'),
                ),
              ],
            ),
          );
        }

        return HomeDashboardPage(
          dashboardData: snapshot.data!,
          profiles: session.profiles,
          activeProfileId: _currentProfileId ?? session.activeProfileId,
          onProfileSelected: (profileId) {
            ref.read(profileSessionProvider.notifier).selectProfile(profileId);
            setState(() {
              _activateProfile(profileId);
            });
          },
          onStartTodayPractice: () => _openLevelMode(context),
          onContinueLevelMode: () => _openLevelMode(context),
          onViewHistory: () => _openHistory(context),
          onOpenWorksheetBuilder: () => _openFreePractice(context),
          onOpenGrowthReport: () => _openGrowthReport(context),
          onCheckInTap: () => _showCheckInCalendar(context),
          onRefresh: _refreshDashboard,
          showCheckInReminder: _todayCheckedIn == false,
        );
      },
    );
  }

  Future<HomeDashboardData> _loadDashboard(String profileId) {
    return _homeRepository.loadDashboard();
  }

  void _activateProfile(String profileId) {
    _currentProfileId = profileId;
    _dashboardFuture = _loadDashboard(profileId);
    _todayCheckedIn = null;
    Future<void>.microtask(() {
      ref.read(levelProgressStoreProvider).clear();
      ref.read(achievementStoreProvider).clear();
      return _refreshCheckInStatus(profileId);
    });
  }

  Future<void> _refreshDashboard() async {
    if (_currentProfileId == null) {
      return;
    }
    setState(() {
      _dashboardFuture = _loadDashboard(_currentProfileId!);
    });
    await _dashboardFuture;
    await _refreshCheckInStatus(_currentProfileId!);
  }

  Future<void> _refreshCheckInStatus(String profileId) async {
    try {
      final db = ref.read(localDatabaseProvider);
      _checkInService =
          CheckInCalendarService(profileId: profileId, db: db);
      final data = await _checkInService!.getCheckInData();
      if (!mounted || _currentProfileId != profileId) return;
      setState(() {
        _todayCheckedIn = data.todayCheckedIn;
      });
    } catch (_) {
      if (!mounted || _currentProfileId != profileId) return;
      setState(() {
        _todayCheckedIn = null;
      });
    }
  }

  Future<void> _openLevelMode(BuildContext context) async {
    final profile = ref.read(profileSessionProvider).activeProfile;
    if (profile == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LevelModePage(
          repository: ref.read(practiceRepositoryProvider),
          profileId: profile.profileId,
          gradeLevel: profile.gradeLevel,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    await _refreshDashboard();
  }

  Future<void> _openFreePractice(BuildContext context) async {
    final profile = ref.read(profileSessionProvider).activeProfile;
    if (profile == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FreePracticePage(
          repository: ref.read(practiceRepositoryProvider),
          profileId: profile.profileId,
          gradeLevel: profile.gradeLevel,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    await _refreshDashboard();
  }

  void _openHistory(BuildContext context) {
    final profile = ref.read(profileSessionProvider).activeProfile;
    if (profile == null) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryPage(
          repository: ref.read(practiceRepositoryProvider),
          profileId: profile.profileId,
        ),
      ),
    );
  }

  void _openGrowthReport(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GrowthReportPage(),
      ),
    );
  }

  /// 显示签到日历
  Future<void> _showCheckInCalendar(BuildContext context) async {
    final profile = ref.read(profileSessionProvider).activeProfile;
    if (profile == null) return;

    final db = ref.read(localDatabaseProvider);
    _checkInService =
        CheckInCalendarService(profileId: profile.profileId, db: db);
    final data = await _checkInService!.getCheckInData();

    if (!context.mounted) return;

    await showDialog(
      context: context,
      builder: (_) => CheckInCalendarDialog(data: data),
    );

    if (!mounted) return;
    await _refreshCheckInStatus(profile.profileId);
  }
}
