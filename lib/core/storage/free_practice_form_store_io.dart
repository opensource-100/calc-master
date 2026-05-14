import 'package:shared_preferences/shared_preferences.dart';

import 'free_practice_form_store.dart';

class SharedPreferencesFreePracticeFormStore implements FreePracticeFormStore {
  String _gradeLevelKey(String profileId) => 'free_practice.$profileId.grade_level';
  String _operationsKey(String profileId) => 'free_practice.$profileId.operations';
  String _questionCountKey(String profileId) => 'free_practice.$profileId.question_count';

  @override
  Future<FreePracticeFormValue?> read(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    final gradeLevel = prefs.getString(_gradeLevelKey(profileId));
    final operationNames = prefs.getStringList(_operationsKey(profileId));
    final questionCount = prefs.getInt(_questionCountKey(profileId));
    if (gradeLevel == null || operationNames == null || questionCount == null) {
      return null;
    }
    return FreePracticeFormValue(
      gradeLevel: gradeLevel,
      operationNames: operationNames,
      questionCount: questionCount,
    );
  }

  @override
  Future<void> write(String profileId, FreePracticeFormValue value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gradeLevelKey(profileId), value.gradeLevel);
    await prefs.setStringList(_operationsKey(profileId), value.operationNames);
    await prefs.setInt(_questionCountKey(profileId), value.questionCount);
  }
}

FreePracticeFormStore createFreePracticeFormStore() => SharedPreferencesFreePracticeFormStore();
