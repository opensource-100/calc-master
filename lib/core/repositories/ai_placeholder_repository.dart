import 'package:calc_master/core/models/parent_plan_request.dart';

abstract class AiPlaceholderRepository {
  Future<void> saveDraft(ParentPlanRequest request);
}
