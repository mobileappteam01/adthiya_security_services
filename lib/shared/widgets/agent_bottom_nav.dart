import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum AgentNavTab { home, guards, reports, profile }

/// Bottom navigation with centered FAB matching the agent home chrome.
///
/// Add Guard (FAB) and Reports are gated by [AppConfig] feature flags.
class AgentBottomNav extends StatelessWidget {
  const AgentBottomNav({
    required this.currentTab,
    required this.onTabSelected,
    required this.onFabPressed,
    super.key,
  });

  final AgentNavTab currentTab;
  final ValueChanged<AgentNavTab> onTabSelected;
  final VoidCallback onFabPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enableAddGuard = AppEnvironment.enableAddGuard;
    final enableReports = AppEnvironment.enableReports;

    final navBar = Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      shadowColor: theme.colorScheme.shadow.withOpacity(0.12),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppDimensions.bottomNavHeight,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  selected: currentTab == AgentNavTab.home,
                  onTap: () => onTabSelected(AgentNavTab.home),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.groups_outlined,
                  label: 'Guards',
                  selected: currentTab == AgentNavTab.guards,
                  onTap: () => onTabSelected(AgentNavTab.guards),
                ),
              ),
              if (enableAddGuard)
                const SizedBox(width: AppDimensions.buttonHeight),
              if (enableReports)
                Expanded(
                  child: _NavItem(
                    icon: Icons.assessment_outlined,
                    label: 'Reports',
                    selected: currentTab == AgentNavTab.reports,
                    onTap: () => onTabSelected(AgentNavTab.reports),
                  ),
                ),
              Expanded(
                child: _NavItem(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  selected: currentTab == AgentNavTab.profile,
                  onTap: () => onTabSelected(AgentNavTab.profile),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!enableAddGuard) {
      return navBar;
    }

    return SizedBox(
      height: AppDimensions.bottomNavHeight + AppSpacing.xl,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          navBar,
          Positioned(
            top: 0,
            child: FloatingActionButton(
              onPressed: onFabPressed,
              elevation: 2,
              backgroundColor: theme.colorScheme.inverseSurface,
              foregroundColor: theme.colorScheme.primary,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, size: AppDimensions.iconLg),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: AppDimensions.iconMd),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
