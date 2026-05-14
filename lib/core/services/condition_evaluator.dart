/// Condition evaluator for achievement conditions.
///
/// Ported from backend/src/engine/condition-evaluator.ts
class ConditionEvaluator {
  /// Evaluates whether all conditions are met.
  bool evaluate(List<dynamic> conditions, Map<String, dynamic> context) {
    if (conditions.isEmpty) return true;

    return conditions.every((condition) {
      final value = getFieldValue(condition['field'] as String, context);
      return compare(value, condition['operator'] as String, condition['value']);
    });
  }

  /// Gets nested field value (e.g. "stats.totalQuestions").
  dynamic getFieldValue(String field, Map<String, dynamic> context) {
    final keys = field.split('.');
    dynamic obj = context;
    for (final key in keys) {
      if (obj == null || obj is! Map) return null;
      obj = obj[key];
    }
    return obj;
  }

  /// Compares a value against an expected value using the given operator.
  bool compare(dynamic value, String operator, dynamic expected) {
    if (value == null) return false;

    switch (operator) {
      case 'eq':
        return value == expected;
      case 'gte':
        return (value as num) >= (expected as num);
      case 'lte':
        return (value as num) <= (expected as num);
      case 'gt':
        return (value as num) > (expected as num);
      case 'lt':
        return (value as num) < (expected as num);
      case 'in':
        return expected is List && expected.contains(value);
      case 'contains':
        return value is List && value.contains(expected);
      default:
        return false;
    }
  }
}
