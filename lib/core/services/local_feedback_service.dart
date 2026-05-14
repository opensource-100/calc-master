import 'package:calc_master/core/storage/local_database.dart';

class LocalFeedbackService {
  final LocalDatabase _db;
  final String _accountId;
  final String _profileId;

  LocalFeedbackService({
    required LocalDatabase db,
    required String accountId,
    required String profileId,
  })  : _db = db,
        _accountId = accountId,
        _profileId = profileId;

  Future<void> submitFeedback(String content) async {
    final db = await _db.db;
    final now = DateTime.now().toIso8601String();

    await db.insert('feedback_submissions', {
      'id': 'feedback-${DateTime.now().millisecondsSinceEpoch}',
      'account_id': _accountId,
      'profile_id': _profileId,
      'content': content,
      'created_at': now,
    });
  }
}
