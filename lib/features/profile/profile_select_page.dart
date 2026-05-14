import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/features/profile/profile_nickname_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// 角色选择/创建页面 - 支持多角色显示、选择、创建和切换
class ProfileSelectPage extends ConsumerStatefulWidget {
  const ProfileSelectPage({super.key});

  @override
  ConsumerState<ProfileSelectPage> createState() => _ProfileSelectPageState();
}

class _ProfileSelectPageState extends ConsumerState<ProfileSelectPage> {
  final TextEditingController _nameController = TextEditingController();
  GradeLevel _gradeLevel = GradeLevel.grade1;
  bool _showCreateForm = false;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(profileSessionProvider);
    final activeProfile = session.activeProfile;

    return Scaffold(
      appBar: AppBar(
        title: Text(_showCreateForm ? '创建新档案' : '选择练习档案'),
      ),
      body: _showCreateForm ? _buildCreateForm(session) : _buildProfileList(session, activeProfile),
    );
  }

  Widget _buildCreateForm(ProfileSessionState session) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('为孩子创建一个练习档案', style: Theme.of(context).textTheme.titleLarge),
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
          onPressed: session.isCreating ? null : _createProfile,
          child: Text(session.isCreating ? '创建中...' : '创建档案'),
        ),
        OutlinedButton(
          onPressed: () => setState(() => _showCreateForm = false),
          child: const Text('返回选择列表'),
        ),
      ],
    );
  }

  Widget _buildProfileList(ProfileSessionState session, activeProfile) {
    if (session.profiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('还没有创建档案', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => setState(() => _showCreateForm = true),
              icon: const Icon(Icons.add),
              label: const Text('创建第一个档案'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...session.profiles.map((profile) {
          final isActive = profile.profileId == activeProfile?.profileId;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isActive
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            child: ListTile(
              leading: CircleAvatar(
                child: Text(profile.displayName[0]),
              ),
              title: Text(profile.displayName),
              subtitle: Text(profile.gradeLevel.label),
              trailing: isActive
                  ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                  : null,
              onTap: () => _selectProfile(profile.profileId),
            ),
          );
        }),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => setState(() => _showCreateForm = true),
          icon: const Icon(Icons.add),
          label: const Text('添加新档案'),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _enterHome,
          child: const Text('进入首页'),
        ),
      ],
    );
  }

  void _selectProfile(String profileId) {
    ref.read(profileSessionProvider.notifier).selectProfile(profileId);
  }

  Future<void> _createProfile() async {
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

    if (!mounted) {
      return;
    }

    setState(() {
      _nameController.clear();
      _nameError = null;
      _showCreateForm = false;
    });
  }

  void _enterHome() {
    final session = ref.read(profileSessionProvider);
    if (session.activeProfile != null) {
      context.go('/home');
    }
  }
}
