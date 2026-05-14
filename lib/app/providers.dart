import 'package:calc_master/app/app_services.dart';
import 'package:calc_master/core/models/child_profile.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/repositories/auth_protocol.dart';
import 'package:calc_master/core/repositories/home_repository.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/repositories/profile_repository.dart';
import 'package:calc_master/core/storage/active_profile_store.dart';
import 'package:calc_master/core/storage/level_progress_store.dart';
import 'package:calc_master/core/storage/local_database.dart';
import 'package:calc_master/features/practice/math_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Authentication state
class AuthState {
  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.accountInfo,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isAuthenticated;
  final AccountInfo? accountInfo;
  final String? errorMessage;

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    AccountInfo? accountInfo,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      accountInfo: accountInfo ?? this.accountInfo,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Auth notifier - manages authentication state.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authRepository) : super(const AuthState());

  final IAuthRepository _authRepository;

  Future<void> loginDemo({String accountId = 'demo-parent'}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final accountInfo = await _authRepository.login(accountId);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        accountInfo: accountInfo,
      );
    } catch (error, stackTrace) {
      debugPrint('AuthNotifier.loginDemo error: $error');
      debugPrint('AuthNotifier.loginDemo stack: $stackTrace');
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    try {
      final accountInfo = await _authRepository.verifyToken();
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: accountInfo != null,
        accountInfo: accountInfo,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
      );
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = const AuthState();
  }

  Future<String?> getAccountId() async {
    return state.accountInfo?.accountId;
  }
}

/// Profile session state
class ProfileSessionState {
  const ProfileSessionState({
    this.isLoading = false,
    this.isCreating = false,
    this.isInitialized = false,
    this.errorMessage,
    this.profiles = const <ChildProfile>[],
    this.activeProfileId,
  });

  final bool isLoading;
  final bool isCreating;
  final bool isInitialized;
  final String? errorMessage;
  final List<ChildProfile> profiles;
  final String? activeProfileId;

  ChildProfile? get activeProfile {
    if (activeProfileId == null) {
      return null;
    }
    for (final profile in profiles) {
      if (profile.profileId == activeProfileId) {
        return profile;
      }
    }
    return null;
  }

  ProfileSessionState copyWith({
    bool? isLoading,
    bool? isCreating,
    bool? isInitialized,
    String? errorMessage,
    List<ChildProfile>? profiles,
    String? activeProfileId,
    bool clearError = false,
  }) {
    return ProfileSessionState(
      isLoading: isLoading ?? this.isLoading,
      isCreating: isCreating ?? this.isCreating,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      profiles: profiles ?? this.profiles,
      activeProfileId: activeProfileId ?? this.activeProfileId,
    );
  }
}

/// Profile session notifier
class ProfileSessionNotifier extends StateNotifier<ProfileSessionState> {
  ProfileSessionNotifier({
    required ProfileRepository repository,
    required AuthNotifier authNotifier,
  })  : _repository = repository,
        // Reserved for future auth state synchronization
        // ignore: unused_field
        _authNotifier = authNotifier,
        super(const ProfileSessionState());

  final ProfileRepository _repository;
  // ignore: unused_field
  final AuthNotifier _authNotifier;
  bool _isDisposed = false;

  bool get _canMutateState => !_isDisposed;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> initialize() async {
    if (!_canMutateState) {
      return;
    }
    if (state.isInitialized || state.isLoading) {
      return;
    }
    await refresh(markInitialized: true);
  }

  Future<void> refresh({bool markInitialized = false}) async {
    if (!_canMutateState) {
      return;
    }
    final currentInitialized = state.isInitialized;
    state = state.copyWith(
      isLoading: true,
      isInitialized: markInitialized ? true : currentInitialized,
      clearError: true,
    );

    try {
      // Load profiles for the current demo account.
      final profiles = await _repository.loadProfiles();
      if (!_canMutateState) {
        return;
      }
      final savedProfileId = await _repository.loadActiveProfileId();
      if (!_canMutateState) {
        return;
      }
      final activeProfileId = _resolveActiveProfileId(profiles, savedProfileId);
      if (activeProfileId != null) {
        await _repository.saveActiveProfileId(activeProfileId);
        if (!_canMutateState) {
          return;
        }
      }
      state = state.copyWith(
        isLoading: false,
        isInitialized: markInitialized ? true : currentInitialized,
        profiles: profiles,
        activeProfileId: activeProfileId,
        clearError: true,
      );
    } catch (error) {
      if (!_canMutateState) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        isInitialized: markInitialized ? true : currentInitialized,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> createProfile({
    required String displayName,
    required GradeLevel gradeLevel,
    int avatarIndex = 0,
  }) async {
    if (!_canMutateState) {
      return;
    }
    state = state.copyWith(isCreating: true, clearError: true);

    try {
      // The data layer resolves the current demo account from the local token.
      final profile = await _repository.createProfile(
        displayName: displayName,
        gradeLevel: gradeLevel,
        avatarIndex: avatarIndex,
      );
      if (!_canMutateState) {
        return;
      }
      final profiles = [...state.profiles, profile];
      await _repository.saveActiveProfileId(profile.profileId);
      if (!_canMutateState) {
        return;
      }
      state = state.copyWith(
        isCreating: false,
        profiles: profiles,
        activeProfileId: profile.profileId,
        clearError: true,
      );
    } catch (error) {
      if (!_canMutateState) {
        return;
      }
      state = state.copyWith(
        isCreating: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> selectProfile(String profileId) async {
    if (!_canMutateState) {
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.saveActiveProfileId(profileId);
      if (!_canMutateState) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        activeProfileId: profileId,
        clearError: true,
      );
    } catch (error) {
      if (!_canMutateState) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  String? _resolveActiveProfileId(
    List<ChildProfile> profiles,
    String? savedProfileId,
  ) {
    if (profiles.isEmpty) {
      return null;
    }
    for (final profile in profiles) {
      if (profile.profileId == savedProfileId) {
        return savedProfileId;
      }
    }
    return profiles.first.profileId;
  }
}

// ============= Providers =============
// These providers throw if accessed before main() initializes them.
// main() overrides all providers with concrete local instances.

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  throw UnimplementedError('localDatabaseProvider must be overridden');
});

final activeProfileStoreProvider = Provider<ActiveProfileStore>((ref) {
  throw UnimplementedError('activeProfileStoreProvider must be overridden');
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  throw UnimplementedError('homeRepositoryProvider must be overridden');
});

final practiceRepositoryProvider = Provider<PracticeRepository>((ref) {
  throw UnimplementedError('practiceRepositoryProvider must be overridden');
});

final mathEngineProvider = Provider<MathEngine>((ref) {
  return appMathEngine;
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  throw UnimplementedError('profileRepositoryProvider must be overridden');
});

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  throw UnimplementedError('authNotifierProvider must be overridden');
});

final profileSessionProvider =
    StateNotifierProvider<ProfileSessionNotifier, ProfileSessionState>((ref) {
  return ProfileSessionNotifier(
    repository: ref.watch(profileRepositoryProvider),
    authNotifier: ref.read(authNotifierProvider.notifier),
  );
});

// Level progress store
final levelProgressStoreProvider =
    ChangeNotifierProvider<LevelProgressStore>((ref) {
  return LevelProgressStore();
});

// Achievement store
final achievementStoreProvider =
    ChangeNotifierProvider<AchievementStore>((ref) {
  return AchievementStore();
});

final checkInRefreshSignalProvider = StateProvider<int>((ref) => 0);
