import 'package:calc_master/core/models/question_spec.dart';
import 'package:calc_master/features/parent/worksheet_generator.dart';

abstract class WorksheetRepository {
  Future<Worksheet> generate(QuestionSpec spec);
}
