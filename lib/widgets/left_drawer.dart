import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/certification_form.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatefulWidget {
  const LeftDrawer({super.key});

  @override
  State<LeftDrawer> createState() => _LeftDrawerState();
}

class _LeftDrawerState extends State<LeftDrawer> {
  bool _busy = false;

  void _closeDrawer(BuildContext context) {
    Scaffold.maybeOf(context)?.closeDrawer();
  }

  Future<void> _openPage<T extends Widget>(
    BuildContext context,
    T page, {
    bool requiresLogin = false,
  }) async {
    if (_busy) return;
    _busy = true;
    try {
      final navigator = Navigator.of(context);
      final fromHome = ModalRoute.of(context)?.isFirst ?? false;
      final alreadyOpen = context.findAncestorWidgetOfExactType<T>() != null;

      _closeDrawer(context);
      if (alreadyOpen) return;
      if (requiresLogin && !await ensureLoggedIn(navigator.context)) return;
      if (!navigator.mounted) return;

      final route = MaterialPageRoute<void>(builder: (_) => page);
      if (fromHome) {
        navigator.push(route);
      } else {
        // Unwind stacked subroutes so drawer navigation leaves [Home, Target].
        navigator.popUntil((r) => r.isFirst);
        navigator.push(route);
      }
    } finally {
      _busy = false;
    }
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _navItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool selected,
    required VoidCallback onTap,
    Color? foregroundColor,
  }) => _DrawerNavTile(
    icon: icon,
    title: title,
    selected: selected,
    onTap: onTap,
    foregroundColor: foregroundColor,
  );

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final textTheme = Theme.of(context).textTheme;
    final isHome = context.findAncestorWidgetOfExactType<MyHomePage>() != null;
    final isProjects =
        context.findAncestorWidgetOfExactType<ProjectListScreen>() != null;
    final isAddProject =
        context.findAncestorWidgetOfExactType<ProjectFormPage>() != null;
    final isCertifications =
        context.findAncestorWidgetOfExactType<CertificationListScreen>() !=
        null;
    final isAddCertification =
        context.findAncestorWidgetOfExactType<CertificationFormPage>() != null;

    return Drawer(
      child: GlassSurface(
        borderRadius: 0,
        blurSigma: 18,
        tintColor: AppColors.glassDrawerFill,
        borderColor: AppColors.glassEdgeTop,
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.base,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              'MyPortfolio',
                              style: textTheme.titleLarge,
                            ),
                          ),
                          Text(
                            '.',
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Glenn Josia Devano', style: textTheme.bodySmall),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: isLoggedIn
                                  ? AppColors.accent
                                  : AppColors.muted,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Text(
                              isLoggedIn ? 'Signed in' : 'Guest',
                              style: textTheme.bodySmall?.copyWith(
                                color: isLoggedIn
                                    ? AppColors.accent
                                    : AppColors.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(),
                _sectionLabel(context, 'Portfolio'),
                _navItem(
                  context,
                  icon: AppIcons.home,
                  title: 'Home',
                  selected: isHome,
                  onTap: () {
                    if (_busy) return;
                    _busy = true;
                    try {
                      _closeDrawer(context);
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    } finally {
                      _busy = false;
                    }
                  },
                ),
                _navItem(
                  context,
                  icon: AppIcons.projects,
                  title: 'Projects',
                  selected: isProjects,
                  onTap: () => _openPage(context, const ProjectListScreen()),
                ),
                _navItem(
                  context,
                  icon: AppIcons.certifications,
                  title: 'Certifications',
                  selected: isCertifications,
                  onTap: () =>
                      _openPage(context, const CertificationListScreen()),
                ),
                const SizedBox(height: AppSpacing.sm),
                _sectionLabel(context, 'Manage'),
                _navItem(
                  context,
                  icon: AppIcons.addProject,
                  title: 'Add Project',
                  selected: isAddProject,
                  onTap: () => _openPage(
                    context,
                    const ProjectFormPage(),
                    requiresLogin: true,
                  ),
                ),
                _navItem(
                  context,
                  icon: AppIcons.addCertification,
                  title: 'Add Certification',
                  selected: isAddCertification,
                  onTap: () => _openPage(
                    context,
                    const CertificationFormPage(),
                    requiresLogin: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _sectionLabel(context, 'Account'),
                _navItem(
                  context,
                  icon: isLoggedIn ? AppIcons.signOut : AppIcons.signIn,
                  title: isLoggedIn ? 'Sign out' : 'Sign in',
                  selected: false,
                  foregroundColor: isLoggedIn
                      ? AppColors.errorText
                      : AppColors.accent,
                  onTap: () async {
                    if (_busy) return;
                    _busy = true;
                    try {
                      final routeContext = Navigator.of(context).context;
                      _closeDrawer(context);
                      if (isLoggedIn) {
                        await signOut(routeContext);
                      } else {
                        await ensureLoggedIn(routeContext);
                      }
                    } finally {
                      _busy = false;
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.base),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatefulWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.foregroundColor,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;
  final Color? foregroundColor;

  @override
  State<_DrawerNavTile> createState() => _DrawerNavTileState();
}

class _DrawerNavTileState extends State<_DrawerNavTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.foregroundColor ?? AppColors.ink;
    final side = _focused
        ? const BorderSide(color: AppColors.accent, width: 2)
        : widget.selected
        ? const BorderSide(color: AppColors.glassActiveBorder, width: 1)
        : BorderSide.none;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      child: Focus(
        canRequestFocus: false,
        onFocusChange: (value) => setState(() => _focused = value),
        child: ListTile(
          dense: true,
          minTileHeight: 48,
          selected: widget.selected,
          selectedTileColor: AppColors.glassActivePill,
          focusColor: AppColors.glassActivePill,
          hoverColor: AppColors.surfaceRaised.withValues(alpha: 0.72),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: side,
          ),
          leading: Icon(
            widget.icon,
            color: widget.selected ? AppColors.accent : color,
            size: 19,
          ),
          title: Text(
            widget.title,
            style: TextStyle(
              color: color,
              fontSize: 14.5,
              fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          onTap: widget.onTap,
        ),
      ),
    );
  }
}
