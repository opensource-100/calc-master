class LocalStore {
  final Map<String, Object?> _values = <String, Object?>{};

  Future<void> save<T>(String key, T value) async {
    _values[key] = value;
  }

  T? read<T>(String key) {
    final value = _values[key];
    if (value is T) {
      return value;
    }
    return null;
  }
}
