import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local auth repository -- simulates authentication for the open-source version.
///
/// Instead of calling a backend for JWT tokens, we store a simple
/// local auth state in SharedPreferences.
class LocalAuthRepository {
  static const _tokenKey = 'local_auth_token';
  static const _accountIdKey = 'local_account_id';

  /// Simulates login. Always succeeds and stores a local "token".
  Future<void> login(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    // Generate a simple local "token" -- not a real JWT, just a marker
    final token = base64Encode(utf8.encode('local-$accountId-${DateTime.now().millisecondsSinceEpoch}'));
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_accountIdKey, accountId);
  }

  /// Verifies if the user is "authenticated" (has a local token).
  Future<LocalAuthResult?> verifyToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final accountId = prefs.getString(_accountIdKey);

    if (token == null || accountId == null) return null;

    return LocalAuthResult(
      token: token,
      accountId: accountId,
      displayName: _deriveDisplayName(accountId),
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  /// Gets the current token.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Logout -- clears local auth state.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_accountIdKey);
  }

  /// Checks if the user is authenticated.
  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }
}

class LocalAuthResult {
  LocalAuthResult({
    required this.token,
    required this.accountId,
    required this.displayName,
    required this.createdAt,
  });

  final String token;
  final String accountId;
  final String displayName;
  final String createdAt;
}

String _deriveDisplayName(String accountId) {
  if (accountId == 'demo-parent' || accountId == 'local-user') {
    return '本地用户';
  }
  return '用户';
}
