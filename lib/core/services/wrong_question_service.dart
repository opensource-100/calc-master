import '../storage/local_database.dart';

/// Wrong question recording service.
/// Ported from backend/src/practice/wrong-question.service.ts
class WrongQuestionService {
  final LocalDatabase _db;

  WrongQuestionService(this._db);

  /// Records wrong attempts from a practice session.
  Future<void> recordWrongQuestions({
    required String profileId,
    required String practiceSessionId,
    required String mode,
    required String completedAt,
    List<Map<String, dynamic>>? attemptDetails,
  }) async {
    if (attemptDetails == null || attemptDetails.isEmpty) return;

    final wrongAttempts = attemptDetails
        .where((attempt) => attempt['isCorrect'] == false)
        .toList();

    if (wrongAttempts.isEmpty) return;

    final db = await _db.db;
    var nextId = 1;

    for (final attempt in wrongAttempts) {
      await db.insert('wrong_questions', {
        'id': 'wrong-${DateTime.now().millisecondsSinceEpoch}-$nextId',
        'profile_id': profileId,
        'practice_session_id': practiceSessionId,
        'mode': mode,
        'expression': attempt['expression'] ?? '',
        'user_answer': attempt['userAnswer']?.toString() ?? '',
        'correct_answer': attempt['correctAnswer']?.toString() ?? '',
        'created_at': completedAt,
      });
      nextId++;
    }
  }
}
