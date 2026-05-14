import 'package:calc_master/core/models/home_dashboard_data.dart';

abstract class HomeRepository {
  Future<HomeDashboardData> loadDashboard();
}
