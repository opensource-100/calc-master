import 'package:calc_master/app/theme_tokens.dart';
import 'package:flutter/material.dart';

class PracticeModeBackButton extends StatelessWidget {
  const PracticeModeBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          style: IconButton.styleFrom(
            foregroundColor: tokens.accentLime,
            backgroundColor: Colors.transparent,
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 48),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
    );
  }
}

class PracticeModeAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const PracticeModeAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      leadingWidth: 68,
      leading: const PracticeModeBackButton(),
    );
  }
}
