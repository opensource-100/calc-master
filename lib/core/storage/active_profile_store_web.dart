// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'active_profile_store.dart';

class WebActiveProfileStore implements ActiveProfileStore {
  static const _key = 'calc_master.active_profile_id';

  @override
  Future<String?> read() async {
    return html.window.localStorage[_key];
  }

  @override
  Future<void> write(String profileId) async {
    html.window.localStorage[_key] = profileId;
  }
}

ActiveProfileStore createActiveProfileStore() => WebActiveProfileStore();
