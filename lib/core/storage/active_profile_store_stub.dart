import 'active_profile_store.dart';

class MemoryActiveProfileStore implements ActiveProfileStore {
  String? _value;

  @override
  Future<String?> read() async => _value;

  @override
  Future<void> write(String profileId) async {
    _value = profileId;
  }
}

ActiveProfileStore createActiveProfileStore() => MemoryActiveProfileStore();
