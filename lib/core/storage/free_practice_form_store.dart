import 'free_practice_form_store_stub.dart'
    if (dart.library.io) 'free_practice_form_store_io.dart'
    if (dart.library.html) 'free_practice_form_store_web.dart';

class FreePracticeFormValue {
  const FreePracticeFormValue({
    required this.gradeLevel,
    required this.operationNames,
    required this.questionCount,
  });

  final String gradeLevel;
  final List<String> operationNames;
  final int questionCount;
}

abstract class FreePracticeFormStore {
  Future<FreePracticeFormValue?> read(String profileId);
  Future<void> write(String profileId, FreePracticeFormValue value);
}

FreePracticeFormStore createDefaultFreePracticeFormStore() {
  return createFreePracticeFormStore();
}
