import 'package:flutter/material.dart';

String achievementSectionTitle(String category) {
  switch (category) {
    case 'habits':
      return '习惯养成';
    case 'progress':
      return '能力进阶';
    case 'challenges':
      return '极限挑战';
    default:
      return category;
  }
}

String achievementSectionGhostIcon(String category) {
  switch (category) {
    case 'habits':
      return 'auto_awesome';
    case 'progress':
      return 'trending_up';
    case 'challenges':
      return 'rocket_launch';
    default:
      return 'workspace_premium';
  }
}

IconData iconForAchievement(String icon) {
  switch (icon) {
    case 'all_inclusive':
      return Icons.all_inclusive_rounded;
    case 'event_available':
      return Icons.event_available_rounded;
    case 'potted_plant':
      return Icons.local_florist_rounded;
    case 'date_range':
      return Icons.date_range_rounded;
    case 'calendar_view_week':
      return Icons.calendar_view_week_rounded;
    case 'calendar_month':
      return Icons.calendar_month_rounded;
    case 'rebase_edit':
      return Icons.edit_calendar_rounded;
    case 'query_stats':
      return Icons.query_stats_rounded;
    case 'hotel_class':
      return Icons.hotel_class_rounded;
    case 'wb_twilight':
      return Icons.wb_twilight_rounded;
    case 'military_tech':
      return Icons.military_tech_rounded;
    case 'grade':
      return Icons.grade_rounded;
    case 'balance':
      return Icons.balance_rounded;
    case 'verified':
      return Icons.verified_rounded;
    case 'psychology':
      return Icons.psychology_rounded;
    case 'upgrade':
      return Icons.upgrade_rounded;
    case 'calculate':
      return Icons.calculate_rounded;
    case 'visibility':
      return Icons.visibility_rounded;
    case 'speed':
      return Icons.speed_rounded;
    case 'school':
      return Icons.school_rounded;
    case 'workspace_premium':
      return Icons.workspace_premium_rounded;
    case 'stars':
      return Icons.stars_rounded;
    case 'auto_awesome':
      return Icons.auto_awesome_rounded;
    case 'bolt':
      return Icons.bolt_rounded;
    case 'electric_bolt':
      return Icons.electric_bolt_rounded;
    case 'thunderstorm':
      return Icons.thunderstorm_rounded;
    case 'history_edu':
      return Icons.history_edu_rounded;
    case 'diamond':
      return Icons.diamond_rounded;
    case 'door_open':
      return Icons.door_front_door_rounded;
    case 'task_alt':
      return Icons.task_alt_rounded;
    default:
      return Icons.workspace_premium_rounded;
  }
}
