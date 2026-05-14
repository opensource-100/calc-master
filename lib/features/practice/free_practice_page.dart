import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/storage/free_practice_form_store.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/features/practice/practice_operation_rules.dart';
import 'package:calc_master/features/practice/practice_mode_app_bar.dart';
import 'package:calc_master/features/practice/question_runner_controller.dart';
import 'package:calc_master/features/practice/question_runner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FreePracticePage extends ConsumerStatefulWidget {
  const FreePracticePage({
    super.key,
    required this.repository,
    required this.profileId,
    required this.gradeLevel,
    this.levelService,
    this.formStore,
  });

  final PracticeRepository repository;
  final String profileId;
  final GradeLevel gradeLevel;
  final LocalLevelService? levelService;
  final FreePracticeFormStore? formStore;

  @override
  ConsumerState<FreePracticePage> createState() => _FreePracticePageState();
}

class _FreePracticePageState extends ConsumerState<FreePracticePage> {
  late final LocalLevelService _levelService;
  late final FreePracticeFormStore _formStore;
  late GradeLevel _selectedGradeLevel;
  int _questionCount = 20;
  late final Set<MathOperation> _selectedOperations;
  bool _isStarting = false;

  static const List<int> _questionCounts = [10, 20, 50, 100];

  @override
  void initState() {
    super.initState();
    _selectedGradeLevel = widget.gradeLevel;
    _selectedOperations = defaultSelectedOperationsForGrade(_selectedGradeLevel);
    _formStore = widget.formStore ?? createDefaultFreePracticeFormStore();
    _levelService = widget.levelService ??
        LocalLevelService(
          db: ref.read(localDatabaseProvider),
          profileId: widget.profileId,
          mathEngine: ref.read(mathEngineProvider),
        );
    _restoreFormState();
  }

  Future<void> _restoreFormState() async {
    final saved = await _formStore.read(widget.profileId);
    if (!mounted || saved == null) {
      return;
    }
    final savedOperations = saved.operationNames
        .map(_operationFromName)
        .whereType<MathOperation>()
        .where(
          (operation) => allowedOperationsForGrade(
            widget.gradeLevel,
          ).contains(operation),
        )
        .toSet();
    setState(() {
      _selectedGradeLevel = widget.gradeLevel;
      _selectedOperations
        ..clear()
        ..addAll(
          savedOperations.isEmpty
              ? defaultSelectedOperationsForGrade(widget.gradeLevel)
              : savedOperations,
        );
      _questionCount = _questionCounts.contains(saved.questionCount) ? saved.questionCount : 20;
    });
  }

  Future<void> _persistFormState() {
    return _formStore.write(
      widget.profileId,
      FreePracticeFormValue(
        gradeLevel: _selectedGradeLevel.name,
        operationNames: _selectedOperations.map((operation) => operation.name).toList(growable: false),
        questionCount: _questionCount,
      ),
    );
  }

  MathOperation? _operationFromName(String value) {
    for (final operation in MathOperation.values) {
      if (operation.name == value) {
        return operation;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Scaffold(
      backgroundColor: tokens.backgroundBase,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tokens.backgroundBase,
              tokens.backgroundDeep,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const PracticeModeAppBar(),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '自由练习配置',
                            style: TextStyle(
                              color: tokens.textPrimary,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _ConfigSection(
                                    index: '01',
                                    title: '选择年级',
                                    child: _GradeGrid(
                                      selectedGradeLevel: _selectedGradeLevel,
                                      onSelected: (grade) {
                                        setState(() {
                                          _selectedGradeLevel = grade;
                                          _selectedOperations
                                            ..clear()
                                            ..addAll(
                                              defaultSelectedOperationsForGrade(
                                                grade,
                                              ),
                                            );
                                        });
                                        _persistFormState();
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _ConfigSection(
                                    index: '02',
                                    title: '运算类型',
                                    child: _OperationGrid(
                                      gradeLevel: _selectedGradeLevel,
                                      selectedOperations: _selectedOperations,
                                      onToggle: (operation) {
                                        setState(() {
                                          if (_selectedOperations
                                              .contains(operation)) {
                                            if (_selectedOperations.length >
                                                1) {
                                              _selectedOperations
                                                  .remove(operation);
                                            }
                                          } else {
                                            _selectedOperations.add(operation);
                                          }
                                        });
                                        _persistFormState();
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _ConfigSection(
                                    index: '03',
                                    title: '题目数量',
                                    child: _QuestionCountRow(
                                      selectedCount: _questionCount,
                                      onSelected: (count) {
                                        setState(() {
                                          _questionCount = count;
                                        });
                                        _persistFormState();
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _isStarting ? null : _startPractice,
                              style: FilledButton.styleFrom(
                                backgroundColor: tokens.accentLime,
                                foregroundColor: const Color(0xFF110B1F),
                                minimumSize: const Size.fromHeight(64),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              child: const Text('开始练习'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startPractice() async {
    setState(() {
      _isStarting = true;
    });

    try {
      final questions = await _levelService.generateFreePracticeQuestions(
        gradeLevel: _selectedGradeLevel.name,
        operations:
            _selectedOperations.map((operation) => operation.name).toList(),
        questionCount: _questionCount,
      );
      final adaptedQuestions = questions.map(LevelQuestionAdapter.new).toList();

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => QuestionRunnerPage(
            controller: QuestionRunnerController(questions: adaptedQuestions),
            title: PracticeMode.free.label,
            mode: PracticeMode.free,
            repository: widget.repository,
            profileId: widget.profileId,
            gradeLevel: _selectedGradeLevel,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('开始自由练习失败：$e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isStarting = false;
        });
      }
    }
  }
}

class _ConfigSection extends StatelessWidget {
  const _ConfigSection({
    required this.index,
    required this.title,
    required this.child,
  });

  final String index;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$index $title',
              style: TextStyle(
                color: tokens.accentLime,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 1,
                color: tokens.softBorder.withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _GradeGrid extends StatelessWidget {
  const _GradeGrid({
    required this.selectedGradeLevel,
    required this.onSelected,
  });

  final GradeLevel selectedGradeLevel;
  final ValueChanged<GradeLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    final grades = GradeLevel.values
        .where((grade) => grade != GradeLevel.unrestricted)
        .toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: grades.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 12,
        childAspectRatio: 3.2,
      ),
      itemBuilder: (context, index) {
        final grade = grades[index];
        final isSelected = grade == selectedGradeLevel;
        final tokens = calcMasterTokens(context);

        return FilledButton(
          onPressed: () => onSelected(grade),
          style: FilledButton.styleFrom(
            backgroundColor:
                isSelected ? tokens.accentLime : tokens.panelSurfaceHigh,
            foregroundColor:
                isSelected ? const Color(0xFF1E2600) : tokens.textPrimary,
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: Text(
            '${index + 1}年级',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: isSelected ? const Color(0xFF1E2600) : tokens.textPrimary,
            ),
          ),
        );
      },
    );
  }
}

class _OperationGrid extends StatelessWidget {
  const _OperationGrid({
    required this.gradeLevel,
    required this.selectedOperations,
    required this.onToggle,
  });

  final GradeLevel gradeLevel;
  final Set<MathOperation> selectedOperations;
  final ValueChanged<MathOperation> onToggle;

  @override
  Widget build(BuildContext context) {
    final items = [
      _OperationCardData(
        operation: MathOperation.add,
        title: '加法练习',
        icon: Icons.add_box_rounded,
        foreground: const Color(0xFFC7BFFF),
        watermark: '+',
      ),
      _OperationCardData(
        operation: MathOperation.subtract,
        title: '减法练习',
        icon: Icons.indeterminate_check_box_rounded,
        foreground: const Color(0xFFC7BFFF),
        watermark: '-',
      ),
      _OperationCardData(
        operation: MathOperation.multiply,
        title: '乘法练习',
        icon: Icons.grid_view_rounded,
        foreground: const Color(0xFFC2EF4E),
        watermark: '×',
      ),
      _OperationCardData(
        operation: MathOperation.divide,
        title: '除法练习',
        icon: Icons.data_exploration_rounded,
        foreground: const Color(0xFFC7BFFF),
        watermark: '÷',
      ),
    ];
    final allowedOperations = allowedOperationsForGrade(gradeLevel).toSet();
    final visibleItems = items
        .where((item) => allowedOperations.contains(item.operation))
        .toList(growable: false);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visibleItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (context, index) {
        final item = visibleItems[index];
        final isSelected = selectedOperations.contains(item.operation);
        return _OperationCard(
          data: item,
          selected: isSelected,
          onTap: () => onToggle(item.operation),
        );
      },
    );
  }
}

class _OperationCardData {
  const _OperationCardData({
    required this.operation,
    required this.title,
    required this.icon,
    required this.foreground,
    required this.watermark,
  });

  final MathOperation operation;
  final String title;
  final IconData icon;
  final Color foreground;
  final String watermark;
}

class _OperationCard extends StatelessWidget {
  const _OperationCard({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _OperationCardData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Material(
      color: selected ? tokens.panelSurfaceHigh : tokens.readableTintSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 112,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? tokens.accentLime : Colors.transparent,
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -2,
                bottom: -16,
                child: Text(
                  data.watermark,
                  style: TextStyle(
                    color: data.foreground
                        .withValues(alpha: selected ? 0.18 : 0.08),
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(data.icon, color: data.foreground, size: 22),
                  const Spacer(),
                  Text(
                    data.title,
                    style: TextStyle(
                      color: tokens.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCountRow extends StatelessWidget {
  const _QuestionCountRow({
    required this.selectedCount,
    required this.onSelected,
  });

  final int selectedCount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      children: _FreePracticePageState._questionCounts.map((count) {
        final isSelected = count == selectedCount;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
                right: count == _FreePracticePageState._questionCounts.last
                    ? 0
                    : 12),
            child: OutlinedButton(
              onPressed: () => onSelected(count),
              style: OutlinedButton.styleFrom(
                backgroundColor:
                    isSelected ? tokens.accentLime : tokens.readableTintSurface,
                foregroundColor:
                    isSelected ? const Color(0xFF110B1F) : tokens.textMuted,
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(
                  color: isSelected
                      ? Colors.transparent
                      : tokens.softBorder.withValues(alpha: 0.18),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
