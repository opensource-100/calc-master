const int kLoopGuardLimit = 1000;

void guardLoopIteration({
  required int iteration,
  required String label,
  int limit = kLoopGuardLimit,
}) {
  if (iteration > limit) {
    throw StateError('$label exceeded loop iteration limit ($limit)');
  }
}
