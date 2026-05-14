import '../services/checkin_service.dart';

/// Local implementation for check-in data.
class LocalCheckinRepository {
  final CheckInService _checkInService;

  LocalCheckinRepository(this._checkInService);

  Future<Map<String, dynamic>> getCheckInData(String profileId) async {
    final [status, history] = await Future.wait([
      _checkInService.getCheckInStatus(profileId),
      _checkInService.getCheckInHistory(profileId),
    ]);

    return {
      'status': status,
      'history': history,
    };
  }

  Future<Map<String, dynamic>> completePractice(String profileId) async {
    return _checkInService.completePractice(profileId);
  }
}
