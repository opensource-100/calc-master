import 'package:calc_master/core/models/achievement_status.dart';
import 'package:flutter/material.dart';

class AchievementCategoryTabs extends StatelessWidget {
  const AchievementCategoryTabs({
    super.key,
    required this.categories,
  });

  final List<AchievementStatusCategory> categories;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      isScrollable: false,
      tabs: categories
          .map(
            (category) => Tab(
              text: category.label,
            ),
          )
          .toList(growable: false),
    );
  }
}
