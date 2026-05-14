import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/level_progress.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/features/level/widgets/level_board_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 关卡选择页面
class LevelSelectPage extends ConsumerStatefulWidget {
  const LevelSelectPage({
    super.key,
    required this.chapterId,
    required this.profileId,
  });

  final int chapterId;
  final String profileId;

  @override
  ConsumerState<LevelSelectPage> createState() => _LevelSelectPageState();
}

class _LevelSelectPageState extends ConsumerState<LevelSelectPage> {
  late final LocalLevelService _levelService;
  Future<ChapterWithLevels>? _chapterFuture;

  @override
  void initState() {
    super.initState();
    _levelService = LocalLevelService(
      db: ref.read(localDatabaseProvider),
      profileId: widget.profileId,
      mathEngine: ref.read(mathEngineProvider),
    );
    _chapterFuture = _levelService.getChapter(widget.chapterId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('第${widget.chapterId}章'),
        centerTitle: true,
        actions: [
          // 章节星星摘要
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: FutureBuilder<ChapterWithLevels>(
                future: _chapterFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final chapter = snapshot.data!;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: colors.tertiary, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${chapter.totalStars}/${chapter.requiredStars}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<ChapterWithLevels>(
        future: _chapterFuture,
        builder: (context, snapshot) {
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
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _chapterFuture = _levelService.getChapter(widget.chapterId);
                      });
                    },
                    child: const Text('重试'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('章节不存在'));
          }

          final chapter = snapshot.data!;

          if (!chapter.isUnlocked) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_rounded,
                    size: 96,
                    color: colors.outline,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '章节未解锁',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.outline,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '需要在前一章获得至少 ${chapter.requiredStars} 颗星',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors.outline,
                        ),
                  ),
                ],
              ),
            );
          }

          // 构建进度映射
          final progressMap = <String, LevelProgress>{};
          for (final level in chapter.levels) {
            final progress = _getLevelProgress(chapter, level.id);
            if (progress != null) {
              progressMap[level.id] = progress;
            }
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // 进度提示
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '已完成 ${chapter.completedLevels}/${chapter.levels.length} 关',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: chapter.completedLevels / chapter.levels.length,
                        minHeight: 8,
                        backgroundColor: colors.outlineVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(colors.tertiary),
                      ),
                    ],
                  ),
                ),
                // 棋盘关卡地图
                LevelBoardMap(
                  levels: chapter.levels,
                  progressMap: progressMap,
                  onLevelTap: (level) => _navigateToLevel(context, level),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  LevelProgress? _getLevelProgress(ChapterWithLevels chapter, String levelId) {
    // TODO: 从 store 或 API 获取实际进度
    return null;
  }

  void _navigateToLevel(BuildContext context, LevelConfig level) {
    // TODO: 导航到关卡答题页面
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('开始关卡：${level.name}')),
    );
  }
}
