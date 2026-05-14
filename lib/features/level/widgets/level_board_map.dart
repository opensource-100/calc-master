import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/level_progress.dart';
import 'package:flutter/material.dart';

/// 棋盘风格关卡地图 - 2D 简洁设计
class LevelBoardMap extends StatelessWidget {
  const LevelBoardMap({
    super.key,
    required this.levels,
    required this.progressMap,
    this.onLevelTap,
    this.columns = 5, // 每行 5 关
  });

  /// 关卡列表
  final List<LevelConfig> levels;

  /// 进度映射：levelId -> LevelProgress
  final Map<String, LevelProgress> progressMap;

  /// 关卡点击回调
  final void Function(LevelConfig level)? onLevelTap;

  /// 每行关卡数
  final int columns;

  @override
  Widget build(BuildContext context) {
    final cellSize = (MediaQuery.of(context).size.width - 32 - (columns - 1) * 12) / columns;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.0,
        ),
        itemCount: levels.length,
        itemBuilder: (context, index) {
          final level = levels[index];
          final progress = progressMap[level.id];
          final isLocked = !_isLevelUnlocked(index);

          return _LevelCell(
            levelNumber: index + 1,
            stars: progress?.stars ?? 0,
            isLocked: isLocked,
            onTap: isLocked ? null : () => onLevelTap?.call(level),
            cellSize: cellSize,
          );
        },
      ),
    );
  }

  bool _isLevelUnlocked(int index) {
    if (index == 0) return true;
    // 前一关已完成则解锁
    final prevLevelId = levels[index - 1].id;
    final prevProgress = progressMap[prevLevelId];
    return prevProgress != null && prevProgress.stars > 0;
  }
}

/// 关卡格子 - 2D 棋盘风格
class _LevelCell extends StatelessWidget {
  const _LevelCell({
    required this.levelNumber,
    required this.stars,
    required this.isLocked,
    this.onTap,
    required this.cellSize,
  });

  final int levelNumber;
  final int stars;
  final bool isLocked;
  final VoidCallback? onTap;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cellSize,
        height: cellSize,
        decoration: BoxDecoration(
          color: isLocked ? colors.surfaceContainerHighest : colors.primaryContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isLocked ? colors.outlineVariant : colors.primary,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 关卡数字
              Text(
                '$levelNumber',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isLocked ? colors.outline : colors.onPrimaryContainer,
                  fontSize: cellSize * 0.35,
                ),
              ),
              const SizedBox(height: 2),
              // 星级显示
              if (!isLocked)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    return Icon(
                      Icons.star_rounded,
                      color: i < stars ? colors.tertiary : colors.outlineVariant,
                      size: cellSize * 0.18,
                    );
                  }),
                )
              else
                Icon(
                  Icons.lock_rounded,
                  color: colors.outline,
                  size: cellSize * 0.18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
