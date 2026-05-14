// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'free_practice_form_store.dart';

class WebFreePracticeFormStore implements FreePracticeFormStore {
  String _gradeLevelKey(String profileId) => 'calc_master.free_practice.$profileId.grade_level';
  String _operationsKey(String profileId) => 'calc_master.free_practice.$profileId.operations';
  String _questionCountKey(String profileId) => 'calc_master.free_practice.$profileId.question_count';

  @override
  Future<FreePracticeFormValue?> read(String profileId) async {
    final gradeLevel = html.window.localStorage[_gradeLevelKey(profileId)];
    final operationNamesRaw = html.window.localStorage[_operationsKey(profileId)];
    final questionCountRaw = html.window.localStorage[_questionCountKey(profileId)];
    if (gradeLevel == null || operationNamesRaw == null || questionCountRaw == null) {
      return null;
    }
    final questionCount = int.tryParse(questionCountRaw);
    if (questionCount == null) {
      return null;
    }
    final operationNames = operationNamesRaw
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
    if (operationNames.isEmpty) {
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
    html.window.localStorage[_gradeLevelKey(profileId)] = value.gradeLevel;
    html.window.localStorage[_operationsKey(profileId)] = value.operationNames.join(',');
    html.window.localStorage[_questionCountKey(profileId)] = value.questionCount.toString();
  }
}

FreePracticeFormStore createFreePracticeFormStore() => WebFreePracticeFormStore();
