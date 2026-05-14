import 'active_profile_store_stub.dart'
    if (dart.library.io) 'active_profile_store_io.dart'
    if (dart.library.html) 'active_profile_store_web.dart';

abstract class ActiveProfileStore {
  Future<String?> read();
  Future<void> write(String profileId);
}

ActiveProfileStore createDefaultActiveProfileStore() {
  return createActiveProfileStore();
}
