const int profileNicknameMaxLength = 30;

String? validateProfileNickname(String value) {
  final nickname = value.trim();
  if (nickname.isEmpty) {
    return '请输入孩子昵称';
  }
  if (nickname.runes.length > profileNicknameMaxLength) {
    return '昵称最多30个字';
  }
  return null;
}
