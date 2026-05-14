import 'free_practice_form_store.dart';

class MemoryFreePracticeFormStore implements FreePracticeFormStore {
  final Map<String, FreePracticeFormValue> _values = <String, FreePracticeFormValue>{};

  @override
  Future<FreePracticeFormValue?> read(String profileId) async => _values[profileId];

  @override
  Future<void> write(String profileId, FreePracticeFormValue value) async {
    _values[profileId] = value;
  }
}

FreePracticeFormStore createFreePracticeFormStore() => MemoryFreePracticeFormStore();
