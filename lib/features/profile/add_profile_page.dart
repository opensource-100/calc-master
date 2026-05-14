import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/features/profile/profile_avatar_art.dart';
import 'package:calc_master/features/profile/profile_nickname_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

class AddProfilePage extends ConsumerStatefulWidget {
  const AddProfilePage({
    super.key,
    this.showBackButton = true,
    this.showSettingsButton = true,
    this.onCreated,
  });

  final bool showBackButton;
  final bool showSettingsButton;
  final Future<void> Function()? onCreated;

  @override
  ConsumerState<AddProfilePage> createState() => _AddProfilePageState();
}

class _AddProfilePageState extends ConsumerState<AddProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  GradeLevel _gradeLevel = GradeLevel.grade2;
  int _avatarIndex = 0;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final session = ref.watch(profileSessionProvider);

    return Scaffold(
      backgroundColor: tokens.backgroundBase,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tokens.backgroundBase,
              const Color(0xFF110B1F),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 104),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                  children: [
                    _Header(
                      onBack: () => Navigator.of(context).maybePop(),
                      showBackButton: widget.showBackButton,
                      showSettingsButton: widget.showSettingsButton,
                    ),
                    const SizedBox(height: 20),
                    _AvatarSection(
                      selectedIndex: _avatarIndex,
                      onSelected: (value) => setState(() => _avatarIndex = value),
                    ),
                    const SizedBox(height: 28),
                    _NicknameSection(
                      controller: _nameController,
                      errorText: _nameError,
                      onChanged: (_) {
                        if (_nameError != null) {
                          setState(() => _nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 28),
                    _GradeSection(
                      selected: _gradeLevel,
                      onSelected: (value) => setState(() => _gradeLevel = value),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _FooterButton(
                  isCreating: session.isCreating,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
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
      avatarIndex: _avatarIndex,
    );

    if (!mounted || ref.read(profileSessionProvider).errorMessage != null) {
      return;
    }

    if (widget.onCreated != null) {
      await widget.onCreated!();
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.showBackButton,
    required this.showSettingsButton,
  });

  final VoidCallback onBack;
  final bool showBackButton;
  final bool showSettingsButton;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (showBackButton) ...[
              IconButton(
                onPressed: onBack,
                visualDensity: VisualDensity.compact,
                color: const Color(0xFFC2EF4E),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 6),
            ],
            const Text(
              '新增档案',
              style: TextStyle(
                color: Color(0xFFC2EF4E),
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        if (showSettingsButton)
          IconButton(
            onPressed: () {},
            visualDensity: VisualDensity.compact,
            color: const Color(0xFFC2EF4E),
            icon: const Icon(Icons.settings_rounded),
          )
        else
          const SizedBox(width: 40),
      ],
    );
  }
}

class _AvatarSection extends StatelessWidget {
  const _AvatarSection({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const _Eyebrow('选择头像'),
            Text(
              '${(selectedIndex + 1).toString().padLeft(2, '0')} / 16',
              style: const TextStyle(
                color: Color(0xFF8E937D),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ProfileAvatarArt.avatarCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => onSelected(index),
              child: Opacity(
                opacity: selectedIndex == index ? 1 : 0.62,
                child: ProfileAvatarArt(
                  avatarIndex: index,
                  size: 68,
                  isSelected: selectedIndex == index,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _NicknameSection extends StatelessWidget {
  const _NicknameSection({
    required this.controller,
    required this.errorText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('孩子昵称'),
        const SizedBox(height: 14),
        TextField(
          controller: controller,
          onChanged: onChanged,
          inputFormatters: [
            LengthLimitingTextInputFormatter(profileNicknameMaxLength),
          ],
          style: const TextStyle(
            color: Color(0xFFE9DEFA),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: '输入孩子名字...',
            errorText: errorText,
            counterText: '',
            hintStyle: const TextStyle(
              color: Color(0x668E937D),
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: const Color(0xFF383147),
            suffixIcon: const Icon(Icons.edit_rounded, color: Color(0x66C2EF4E)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0x66F9FFDF), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          ),
        ),
      ],
    );
  }
}

class _GradeSection extends StatelessWidget {
  const _GradeSection({
    required this.selected,
    required this.onSelected,
  });

  final GradeLevel selected;
  final ValueChanged<GradeLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    final grades = GradeLevel.values.where((item) => item != GradeLevel.unrestricted).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('就读年级'),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: grades.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.15,
          ),
          itemBuilder: (context, index) {
            final grade = grades[index];
            final isSelected = grade == selected;
            return FilledButton(
              onPressed: () => onSelected(grade),
              style: FilledButton.styleFrom(
                backgroundColor: isSelected ? const Color(0xFF443798) : const Color(0xFF2D273C),
                foregroundColor: isSelected ? const Color(0xFFC2EF4E) : const Color(0xFFE9DEFA),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(
                  color: isSelected ? const Color(0x4DC2EF4E) : const Color(0x26444936),
                ),
                elevation: 0,
              ),
              child: Text(
                _labelForGrade(grade),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            );
          },
        ),
      ],
    );
  }

  String _labelForGrade(GradeLevel grade) {
    return switch (grade) {
      GradeLevel.grade1 => '1年级',
      GradeLevel.grade2 => '2年级',
      GradeLevel.grade3 => '3年级',
      GradeLevel.grade4 => '4年级',
      GradeLevel.grade5 => '5年级',
      GradeLevel.grade6 => '6年级',
      GradeLevel.unrestricted => '不限',
    };
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.isCreating,
    required this.onPressed,
  });

  final bool isCreating;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      decoration: BoxDecoration(
        color: const Color(0xE6110B1F),
        border: Border(top: BorderSide(color: const Color(0xFF444936).withValues(alpha: 0.15))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isCreating ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC2EF4E),
              foregroundColor: const Color(0xFF273500),
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
              ),
              elevation: 0,
            ),
            child: Text(isCreating ? '创建中...' : '确认并创建'),
          ),
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFC7BFFF),
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
      ),
    );
  }
}
