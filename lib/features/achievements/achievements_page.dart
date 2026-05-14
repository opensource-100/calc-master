import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/achievement_wall.dart';
import 'package:calc_master/core/services/achievement_service.dart';
import 'package:calc_master/features/achievements/widgets/achievement_grid_card.dart';
import 'package:calc_master/features/achievements/widgets/achievement_highlight_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AchievementsPage extends ConsumerStatefulWidget {
  const AchievementsPage({super.key});

  @override
  ConsumerState<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends ConsumerState<AchievementsPage> {
  late final AchievementService _achievementService;
  Future<AchievementWallResponse>? _wallFuture;
  final _sectionKeys = <String, GlobalKey>{};
  final _scrollController = ScrollController();
  String? _activeSectionId;
  List<String> _sectionOrder = const [];

  @override
  void initState() {
    super.initState();
    final db = ref.read(localDatabaseProvider);
    final session = ref.read(profileSessionProvider);
    final profileId = session.activeProfileId;

    if (profileId != null) {
      _achievementService = AchievementService(db);
      _wallFuture = _achievementService.getAchievementWall(profileId);
    }
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = calcMasterTokens(context);

    return FutureBuilder<AchievementWallResponse>(
      future: _wallFuture,
      builder: (context, snapshot) {
        final wall = snapshot.data;

        return Scaffold(
          backgroundColor: tokens.backgroundBase,
          appBar: AppBar(
            backgroundColor: const Color(0xFF110B1F),
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(
                Icons.arrow_back_rounded,
                color: tokens.accentLime,
              ),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                Text(
                  wall?.pageTitle ?? '成就勋章',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.accentLime,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                ),
              ],
            ),
            actions: const [
              Icon(Icons.search_rounded),
              SizedBox(width: 8),
              Icon(Icons.more_vert_rounded),
              SizedBox(width: 12),
            ],
          ),
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  tokens.backgroundBase,
                  tokens.backgroundDeep,
                ],
              ),
            ),
            child: Builder(
              builder: (context) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 64,
                          color: colors.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '加载失败',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error.toString(),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.outline,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                if (wall == null || wall.sections.isEmpty) {
                  return const Center(child: Text('暂无成就数据'));
                }

                _activeSectionId ??= wall.sections.first.id;
                _sectionOrder = wall.sections.map((section) => section.id).toList(growable: false);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: tokens.panelSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                          boxShadow: [tokens.cardShadow],
                        ),
                        child: Row(
                          children: [
                            for (final section in wall.sections)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2),
                                  child: _SectionChip(
                                    label: _chipLabel(section.id),
                                    isActive: _activeSectionId == section.id,
                                    onTap: () => _scrollToSection(section.id),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: ListView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        children: [
                          for (var index = 0; index < wall.sections.length; index++)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: index == wall.sections.length - 1 ? 0 : 28,
                              ),
                              child: _buildCategorySection(wall.sections[index]),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategorySection(AchievementWallSection section) {
    final colors = Theme.of(context).colorScheme;
    final tokens = calcMasterTokens(context);
    final accent = _accentColor(section.id, tokens);

    if (section.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 64,
              color: colors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              '暂无成就',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.outline,
                  ),
            ),
          ],
        ),
      );
    }

    final key = _sectionKeys.putIfAbsent(section.id, GlobalKey.new);

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              section.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AchievementHighlightCard(
          sectionId: section.id,
          achievement: section.majorCard,
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: section.items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.88,
          ),
          itemBuilder: (context, index) {
            return AchievementGridCard(
              sectionId: section.id,
              achievement: section.items[index],
            );
          },
        ),
      ],
    );
  }

  Color _accentColor(String category, CalcMasterThemeTokens tokens) {
    switch (category) {
      case 'habits':
        return tokens.accentLime;
      case 'progress':
        return const Color(0xFFC7BFFF);
      case 'challenges':
        return const Color(0xFFFFB68E);
      default:
        return tokens.accentLime;
    }
  }

  String _chipLabel(String sectionId) {
    switch (sectionId) {
      case 'habits':
        return '习惯类';
      case 'progress':
        return '进步类';
      case 'challenges':
        return '挑战类';
      default:
        return sectionId;
    }
  }

  Future<void> _scrollToSection(String sectionId) async {
    final targetContext = _sectionKeys[sectionId]?.currentContext;
    if (!mounted || !_scrollController.hasClients) {
      return;
    }
    setState(() {
      _activeSectionId = sectionId;
    });

    final sectionIndex = _sectionOrder.indexOf(sectionId);
    if (sectionIndex >= 0 && _sectionOrder.length > 1) {
      final ratio = sectionIndex / (_sectionOrder.length - 1);
      final estimatedOffset = _scrollController.position.maxScrollExtent * ratio;
      await _scrollController.animateTo(
        estimatedOffset,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
    if (!mounted) {
      return;
    }

    final refreshedContext = _sectionKeys[sectionId]?.currentContext ?? targetContext;
    if (refreshedContext == null || !refreshedContext.mounted) {
      return;
    }
    await Scrollable.ensureVisible(
      refreshedContext,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  void _handleScroll() {
    if (!mounted || _sectionKeys.isEmpty) {
      return;
    }

    const threshold = kToolbarHeight + 72;
    String? nextActive;
    double bestDistance = double.infinity;

    for (final entry in _sectionKeys.entries) {
      final context = entry.value.currentContext;
      if (context == null) {
        continue;
      }
      final renderObject = context.findRenderObject();
      if (renderObject is! RenderBox) {
        continue;
      }
      final dy = renderObject.localToGlobal(Offset.zero).dy;
      final distance = (dy - threshold).abs();

      if (dy <= threshold + 24 && distance < bestDistance) {
        bestDistance = distance;
        nextActive = entry.key;
      }
    }

    nextActive ??= _sectionKeys.keys.first;
    if (nextActive != _activeSectionId) {
      setState(() {
        _activeSectionId = nextActive;
      });
    }
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Material(
      color: isActive ? tokens.panelSurfaceHigh : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isActive ? tokens.accentLime : tokens.textMuted,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
          ),
        ),
      ),
    );
  }
}
