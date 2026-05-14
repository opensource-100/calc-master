import 'package:calc_master/app/providers.dart';
import 'package:calc_master/features/profile/add_profile_page.dart';
import 'package:calc_master/features/profile/profile_select_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileGatePage extends ConsumerStatefulWidget {
  const ProfileGatePage({super.key});

  @override
  ConsumerState<ProfileGatePage> createState() => _ProfileGatePageState();
}

class _ProfileGatePageState extends ConsumerState<ProfileGatePage> {
  bool _hasRedirected = false;
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      await ref.read(authNotifierProvider.notifier).checkAuth();
      setState(() {
        _isCheckingAuth = false;
      });
      final authState = ref.read(authNotifierProvider);
      if (!authState.isAuthenticated) {
        // Not authenticated, redirect to login
        if (mounted) {
          context.go('/login');
        }
        return;
      }
      // Authenticated, reload profiles because the previous account's profile
      // session may still be in memory after logout/login switching.
      ref.read(profileSessionProvider.notifier).refresh(markInitialized: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final session = ref.watch(profileSessionProvider);

    // Show loading while checking auth or loading profiles
    if (_isCheckingAuth || authState.isLoading || session.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // If not authenticated, redirect to login
    if (!authState.isAuthenticated && !_hasRedirected) {
      _hasRedirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/login');
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (session.errorMessage != null && session.profiles.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('儿童档案加载失败'),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  session.errorMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(profileSessionProvider.notifier).refresh(),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      );
    }

    if (session.profiles.isEmpty) {
      return AddProfilePage(
        showBackButton: false,
        showSettingsButton: false,
        onCreated: () async {
          if (mounted) {
            context.go('/home');
          }
        },
      );
    }

    // 如果有活跃档案，自动跳转到首页
    if (session.activeProfile != null && !_hasRedirected) {
      _hasRedirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/home');
        }
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 否则显示档案选择页面
    return const ProfileSelectPage();
  }
}
