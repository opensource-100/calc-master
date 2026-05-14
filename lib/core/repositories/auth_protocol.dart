import 'local_auth_repository.dart';

/// Protocol for auth operations used by AuthNotifier.
///
/// This abstracts away the implementation (HTTP vs local) so that
/// AuthNotifier can work with either.
abstract class IAuthRepository {
  Future<AccountInfo> login(String accountId);
  Future<AccountInfo?> verifyToken();
  Future<String?> getToken();
  Future<void> logout();
  Future<bool> isAuthenticated();
}

/// Account info returned by auth operations.
class AccountInfo {
  AccountInfo({
    required this.accountId,
    required this.displayName,
    required this.createdAt,
  });
  final String accountId;
  final String displayName;
  final String createdAt;
}

/// Local implementation of IAuthRepository.
class LocalAuthRepositoryImpl implements IAuthRepository {
  LocalAuthRepositoryImpl({
    required this.localAuth,
  });

  final LocalAuthRepository localAuth;

  @override
  Future<AccountInfo> login(String accountId) async {
    await localAuth.login(accountId);
    return AccountInfo(
      accountId: accountId,
      displayName: _deriveDisplayName(accountId),
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  @override
  Future<AccountInfo?> verifyToken() async {
    final result = await localAuth.verifyToken();
    if (result == null) return null;
    return AccountInfo(
      accountId: result.accountId,
      displayName: result.displayName,
      createdAt: result.createdAt,
    );
  }

  @override
  Future<String?> getToken() async {
    return localAuth.getToken();
  }

  @override
  Future<void> logout() async {
    await localAuth.logout();
  }

  @override
  Future<bool> isAuthenticated() async {
    return localAuth.isAuthenticated();
  }
}

String _deriveDisplayName(String accountId) {
  if (accountId == 'demo-parent' || accountId == 'local-user') {
    return '本地用户';
  }
  return '用户';
}
