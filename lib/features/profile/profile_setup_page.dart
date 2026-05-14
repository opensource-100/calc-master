import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/features/profile/profile_nickname_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class ProfileSetupPage extends ConsumerStatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  ConsumerState<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends ConsumerState<ProfileSetupPage> {
  final TextEditingController _nameController = TextEditingController();
  GradeLevel _gradeLevel = GradeLevel.grade1;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(profileSessionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('创建儿童档案')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('先为孩子创建一个练习档案', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            inputFormatters: [
              LengthLimitingTextInputFormatter(profileNicknameMaxLength),
            ],
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            decoration: InputDecoration(
              labelText: '孩子昵称',
              hintText: '例如：小满同学',
              errorText: _nameError,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<GradeLevel>(
            value: _gradeLevel,
            decoration: const InputDecoration(labelText: '当前年级'),
            items: GradeLevel.values
                .where((level) => level != GradeLevel.unrestricted)
                .map(
                  (level) => DropdownMenuItem<GradeLevel>(
                    value: level,
                    child: Text(level.label),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              setState(() {
                _gradeLevel = value;
              });
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: session.isCreating ? null : _submit,
            child: Text(session.isCreating ? '创建中...' : '创建并进入首页'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final nameError = validateProfileNickname(name);
    if (nameError != null) {
      setState(() => _nameError = nameError);
      return;
    }

    await ref.read(profileSessionProvider.notifier).createProfile(
          displayName: name,
          gradeLevel: _gradeLevel,
        );

    if (!mounted || ref.read(profileSessionProvider).activeProfile == null) {
      return;
    }

    context.go('/home');
  }
}
