import 'package:calc_master/app/theme_tokens.dart';
import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final Widget body;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = <_AppDestination>[
    _AppDestination(label: '首页', icon: Icons.home),
    _AppDestination(label: '练习', icon: Icons.calculate),
    _AppDestination(label: '助手', icon: Icons.smart_toy),
    _AppDestination(label: '我的', icon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 768;
        if (isDesktop) {
          return Scaffold(
            backgroundColor: tokens.backgroundDeep,
            body: Row(
              children: [
                _DesktopSidebar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  destinations: _destinations,
                ),
                Expanded(
                  child: SafeArea(
                    left: false,
                    bottom: false,
                    child: body,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: tokens.backgroundDeep,
          body: SafeArea(
            bottom: false,
            child: body,
          ),
          bottomNavigationBar: _MobileBottomNav(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: _destinations,
          ),
        );
      },
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  const _MobileBottomNav({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<_AppDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        decoration: BoxDecoration(
          color: tokens.backgroundDeep.withValues(alpha: 0.98),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int index = 0; index < destinations.length; index++)
              _MobileNavButton(
                destination: destinations[index],
                selected: selectedIndex == index,
                onTap: () => onDestinationSelected(index),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileNavButton extends StatelessWidget {
  const _MobileNavButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final foreground = selected ? tokens.accentLime : const Color(0xFF64748B);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radiusStandard),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 20 : 8,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? tokens.panelSurfaceHigh : Colors.transparent,
          borderRadius: BorderRadius.circular(tokens.radiusStandard),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(destination.icon, size: 24, color: foreground),
            const SizedBox(height: 2),
            Text(
              destination.label,
              style: TextStyle(
                color: foreground,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<_AppDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      width: 64,
      decoration: BoxDecoration(
        color: tokens.backgroundDeep,
        border: Border(
          right: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            SizedBox(
              width: 36,
              height: 36,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Image.asset(
                  'logo-resources/logo-preview.png',
                  key: const Key('desktop-sidebar-logo'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 40),
            for (int index = 0; index < destinations.length; index++) ...[
              _DesktopNavButton(
                destination: destinations[index],
                selected: selectedIndex == index,
                onTap: () => onDestinationSelected(index),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}

class _DesktopNavButton extends StatelessWidget {
  const _DesktopNavButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return IconButton(
      tooltip: destination.label,
      onPressed: onTap,
      icon: Icon(
        destination.icon,
        color: selected ? tokens.accentLime : const Color(0xFF64748B),
      ),
    );
  }
}

class _AppDestination {
  const _AppDestination({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
