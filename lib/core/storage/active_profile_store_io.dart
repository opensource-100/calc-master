import 'package:shared_preferences/shared_preferences.dart';

import 'active_profile_store.dart';

class SharedPreferencesActiveProfileStore implements ActiveProfileStore {
  static const _key = 'calc_master.active_profile_id';

  @override
  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  @override
  Future<void> write(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, profileId);
  }
}

ActiveProfileStore createActiveProfileStore() => SharedPreferencesActiveProfileStore();
