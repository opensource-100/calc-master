import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/features/growth/growth_report_page.dart';
import 'package:calc_master/features/parent/pdf_delivery_service.dart';
import 'package:calc_master/features/parent/pdf_export_service.dart';
import 'package:calc_master/features/parent/worksheet_generator.dart';
import 'package:calc_master/features/practice/practice_operation_rules.dart';
import 'package:calc_master/features/practice/practice_mode_app_bar.dart';
import 'package:calc_master/features/results/wrong_notebook_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ParentAssistantPage extends StatelessWidget {
  ParentAssistantPage({
    super.key,
    WorksheetGenerator? generator,
    PdfExportService? pdfExportService,
    PdfDeliveryService? pdfDeliveryService,
  })  : _generator = generator ?? WorksheetGenerator(),
        _pdfExportService = pdfExportService ?? PdfExportService(),
        _pdfDeliveryService = pdfDeliveryService ?? PdfDeliveryService();

  final WorksheetGenerator _generator;
  final PdfExportService _pdfExportService;
  final PdfDeliveryService _pdfDeliveryService;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return DecoratedBox(
      decoration: BoxDecoration(color: tokens.backgroundDeep),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AssistantHeader(tokens: tokens),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 18,
                      childAspectRatio: 0.96,
                      children: [
                        _AssistantTile(
                          title: '打印练习',
                          subtitle: '自定义出题，导出PDF',
                          icon: Icons.description_outlined,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WorksheetBuilderPage(
                                  generator: _generator,
                                  pdfExportService: _pdfExportService,
                                  pdfDeliveryService: _pdfDeliveryService,
                                ),
                              ),
                            );
                          },
                        ),
                        _AssistantTile(
                          title: '错题列表',
                          subtitle: '精准攻克，查漏补缺',
                          icon: Icons.auto_fix_high_outlined,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const WrongNotebookPage(),
                              ),
                            );
                          },
                        ),
                        _AssistantTile(
                          title: '成长报告',
                          subtitle: '学习趋势，进步可见',
                          icon: Icons.bubble_chart_outlined,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const GrowthReportPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AssistantHeader extends StatelessWidget {
  const _AssistantHeader({
    required this.tokens,
  });

  final CalcMasterThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.data_exploration_outlined,
              size: 20,
              color: tokens.accentLime,
            ),
            const SizedBox(width: 8),
            Text(
              '家长助手',
              style: TextStyle(
                color: tokens.accentLime,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 40,
              height: 0.94,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
            children: [
              const TextSpan(text: '智慧辅助'),
              TextSpan(
                text: '.',
                style: TextStyle(color: tokens.accentLime),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AssistantTile extends StatelessWidget {
  const _AssistantTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.panelSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.accentLime.withValues(alpha: 0.08),
            blurRadius: 18,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: tokens.accentPurple.withValues(alpha: 0.05),
            blurRadius: 28,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 30,
                  color: tokens.accentLime,
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: tokens.textMuted,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 14,
                    color: tokens.textFaint.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorksheetBuilderPage extends ConsumerStatefulWidget {
  const WorksheetBuilderPage({
    super.key,
    required this.generator,
    required this.pdfExportService,
    required this.pdfDeliveryService,
  });

  final WorksheetGenerator generator;
  final PdfExportService pdfExportService;
  final PdfDeliveryService pdfDeliveryService;

  @override
  ConsumerState<WorksheetBuilderPage> createState() =>
      _WorksheetBuilderPageState();
}

class _WorksheetBuilderPageState extends ConsumerState<WorksheetBuilderPage> {
  late final LocalLevelService _levelService;
  late GradeLevel _gradeLevel;
  int _questionCount = 20;
  late final Set<MathOperation> _selectedOperations;
  bool _isExporting = false;

  static const List<int> _questionCounts = [10, 20, 50, 100];

  @override
  void initState() {
    super.initState();
    final profileId = ref.read(profileSessionProvider).activeProfile?.profileId ?? 'unknown';
    _levelService = LocalLevelService(
      db: ref.read(localDatabaseProvider),
      profileId: profileId,
      mathEngine: ref.read(mathEngineProvider),
    );
    _gradeLevel = ref.read(profileSessionProvider).activeProfile?.gradeLevel ??
        GradeLevel.grade2;
    _selectedOperations = defaultSelectedOperationsForGrade(_gradeLevel);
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
                            '导出 PDF 配置',
                            style: TextStyle(
                              color: tokens.textPrimary,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '按自由练习规则取题，整理成可打印的家庭练习单。',
                            style: TextStyle(
                              color: tokens.textMuted,
                              fontSize: 15,
                              height: 1.4,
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
                                      selectedGradeLevel: _gradeLevel,
                                      onSelected: (grade) {
                                        setState(() {
                                          _gradeLevel = grade;
                                          _selectedOperations
                                            ..clear()
                                            ..addAll(
                                              defaultSelectedOperationsForGrade(
                                                grade,
                                              ),
                                            );
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _ConfigSection(
                                    index: '02',
                                    title: '运算类型',
                                    child: _OperationGrid(
                                      gradeLevel: _gradeLevel,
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
                              onPressed: _isExporting ? null : _exportPdf,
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
                              child: Text(_isExporting ? '导出中...' : '导出 PDF'),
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

  Future<void> _exportPdf() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final questions = await _levelService.generateFreePracticeQuestions(
        gradeLevel: _gradeLevel.name,
        operations:
            _selectedOperations.map((operation) => operation.name).toList(),
        questionCount: _questionCount,
      );
      final worksheet = widget.generator.fromExpressions(
        title: '${_gradeLevel.label}口算练习',
        expressions: questions
            .map((question) => question.expression)
            .toList(growable: false),
      );
      final bytes = await widget.pdfExportService.buildWorksheetPdf(worksheet);
      final fileName =
          'calc-master-${_gradeLevel.name}-${DateTime.now().millisecondsSinceEpoch}.pdf';
      final delivery = await widget.pdfDeliveryService.deliver(
        bytes: bytes,
        fileName: fileName,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(delivery.message)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导出 PDF 失败：$error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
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
      children: _WorksheetBuilderPageState._questionCounts.map((count) {
        final isSelected = count == selectedCount;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: count == _WorksheetBuilderPageState._questionCounts.last
                  ? 0
                  : 12,
            ),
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
