import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';

enum NavTab { home, projects, certifications }

class FloatingNavDock extends StatelessWidget {
  const FloatingNavDock({required this.current, super.key});

  final NavTab current;

  void _select(BuildContext context, NavTab target) {
    if (target == current) return;
    final navigator = Navigator.of(context);
    if (target == NavTab.home) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }
    final page = target == NavTab.projects
        ? const ProjectListScreen()
        : const CertificationListScreen();
    final route = MaterialPageRoute<void>(builder: (_) => page);
    if (ModalRoute.of(context)?.isFirst ?? false) {
      navigator.push(route);
    } else {
      navigator.popUntil((r) => r.isFirst);
      navigator.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final compact = width < 300 || textScale > 1.35;
    final fullCertsLabel = width >= 360 && textScale <= 1.15;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00071525), Color(0xD9071525)],
          stops: [0.0, 0.72],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.base,
          AppSpacing.md,
          AppSpacing.base,
          bottomInset + AppSpacing.md,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.maxDockWidth),
            child: Semantics(
              container: true,
              label: 'Primary navigation',
              child: GlassSurface(
                borderRadius: AppRadius.pill,
                blurSigma: 20,
                tintColor: AppColors.glassDockFill,
                borderColor: AppColors.glassEdgeTop,
                elevated: true,
                padding: const EdgeInsets.all(6),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(
                      child: _DockItem(
                        label: 'Home',
                        icon: AppIcons.home,
                        selected: current == NavTab.home,
                        compact: compact,
                        onTap: () => _select(context, NavTab.home),
                      ),
                    ),
                    Expanded(
                      child: _DockItem(
                        label: 'Projects',
                        icon: AppIcons.projects,
                        selected: current == NavTab.projects,
                        compact: compact,
                        onTap: () => _select(context, NavTab.projects),
                      ),
                    ),
                    Expanded(
                      child: _DockItem(
                        label: fullCertsLabel ? 'Certifications' : 'Certs',
                        semanticLabel: fullCertsLabel ? null : 'Certifications',
                        icon: AppIcons.certifications,
                        selected: current == NavTab.certifications,
                        compact: compact,
                        onTap: () => _select(context, NavTab.certifications),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatefulWidget {
  const _DockItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.compact,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final String? semanticLabel;
  final IconData icon;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_DockItem> createState() => _DockItemState();
}

class _DockItemState extends State<_DockItem> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final color = widget.selected ? AppColors.ink : AppColors.muted;
    final duration = AppMotion.resolve(context, AppMotion.component);
    final accessibleName = widget.semanticLabel ?? widget.label;
    final borderColor = _focused
        ? AppColors.accent
        : widget.selected
        ? (highContrast ? AppColors.ink : AppColors.glassActiveBorder)
        : Colors.transparent;

    Widget item = Semantics(
      button: true,
      selected: widget.selected,
      label: accessibleName,
      excludeSemantics: true,
      child: PressScale(
        pressedScale: 0.96,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onFocusChange: (value) => setState(() => _focused = value),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            splashColor: AppColors.accent.withValues(alpha: 0.14),
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.curve,
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: widget.selected
                    ? AppColors.glassActivePill
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: borderColor, width: _focused ? 2 : 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, size: 19, color: color),
                  if (!widget.compact) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: color,
                        height: 1.15,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.compact || widget.semanticLabel != null) {
      item = Tooltip(
        message: accessibleName,
        excludeFromSemantics: true,
        child: item,
      );
    }

    return item;
  }
}
