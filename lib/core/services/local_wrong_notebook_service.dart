import 'package:calc_master/core/models/wrong_notebook.dart';
import 'package:calc_master/core/storage/local_database.dart';

class LocalWrongNotebookService {
  final LocalDatabase _db;
  final String _profileId;

  LocalWrongNotebookService({
    required LocalDatabase db,
    required String profileId,
  })  : _db = db,
        _profileId = profileId;

  Future<WrongNotebookSnapshot> getWrongNotebook() async {
    final db = await _db.db;

    final rows = await db.rawQuery('''
      SELECT expression, correct_answer, user_answer,
             COUNT(*) as wrong_count
      FROM wrong_questions
      WHERE profile_id = ?
      GROUP BY expression
      ORDER BY wrong_count DESC
    ''', [_profileId]);

    final totalWrongCount = rows.fold<int>(0, (sum, r) => sum + (r['wrong_count'] as num).toInt());

    final items = rows.map((row) {
      return WrongNotebookItem(
        expression: row['expression'] as String,
        wrongAnswer: row['user_answer'] as String,
        correctAnswer: row['correct_answer'] as String,
        wrongCount: (row['wrong_count'] as num).toInt(),
      );
    }).toList();

    // Group by operation type
    final groups = <WrongNotebookGroup>[];
    final addItems = <WrongNotebookItem>[];
    final subtractItems = <WrongNotebookItem>[];
    final multiplyItems = <WrongNotebookItem>[];
    final divideItems = <WrongNotebookItem>[];

    for (final item in items) {
      if (item.expression.contains('×')) {
        multiplyItems.add(item);
      } else if (item.expression.contains('÷')) {
        divideItems.add(item);
      } else if (item.expression.contains('-')) {
        subtractItems.add(item);
      } else {
        addItems.add(item);
      }
    }

    if (addItems.isNotEmpty) {
      groups.add(WrongNotebookGroup(title: '加法错题', items: addItems));
    }
    if (subtractItems.isNotEmpty) {
      groups.add(WrongNotebookGroup(title: '减法错题', items: subtractItems));
    }
    if (multiplyItems.isNotEmpty) {
      groups.add(WrongNotebookGroup(title: '乘法错题', items: multiplyItems));
    }
    if (divideItems.isNotEmpty) {
      groups.add(WrongNotebookGroup(title: '除法错题', items: divideItems));
    }

    return WrongNotebookSnapshot(
      overview: WrongNotebookOverview(
        totalWrongCount: totalWrongCount,
        conqueredCount: 0,
      ),
      groups: groups,
    );
  }
}
