import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';
import 'package:myportofolio_mobile/widgets/technology_icon.dart';

enum TechnologyChipDensity { compact, standard, detail }

/// Non-interactive metadata chip pairing a brand icon with its technology name.
class TechnologyChip extends StatelessWidget {
  const TechnologyChip({
    required this.technology,
    this.density = TechnologyChipDensity.standard,
    super.key,
  });

  final ResolvedTechnology technology;
  final TechnologyChipDensity density;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (iconSize, gap, padding, background, textStyle) = switch (density) {
      TechnologyChipDensity.compact => (
        15.0,
        5.0,
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        AppColors.surfaceRaised,
        textTheme.bodySmall?.copyWith(
          color: AppColors.ink,
          fontWeight: FontWeight.w500,
        ),
      ),
      TechnologyChipDensity.standard => (
        16.0,
        6.0,
        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        AppColors.surfaceRaised,
        textTheme.bodySmall?.copyWith(
          color: AppColors.ink,
          fontWeight: FontWeight.w500,
        ),
      ),
      TechnologyChipDensity.detail => (
        19.0,
        8.0,
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        AppColors.surface,
        textTheme.labelMedium,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            TechnologyIcon(
              technology: technology,
              size: iconSize,
              decorative: true,
            ),
            Flexible(child: Text(technology.displayLabel, style: textStyle)),
          ],
        ),
      ),
    );
  }
}

/// Adaptive wrap layout for technology chips with optional list-card overflow badge.
class TechnologyChipWrap extends StatelessWidget {
  const TechnologyChipWrap({
    required this.technologies,
    this.density = TechnologyChipDensity.standard,
    this.maxVisible,
    super.key,
  });

  final List<ResolvedTechnology> technologies;
  final TechnologyChipDensity density;
  final int? maxVisible;

  @override
  Widget build(BuildContext context) {
    if (technologies.isEmpty) return const SizedBox.shrink();
    final cap = maxVisible;
    final visible = cap != null && technologies.length > cap
        ? technologies.take(cap).toList()
        : technologies;
    final overflow = technologies.length - visible.length;
    final gap = density == TechnologyChipDensity.compact ? 6.0 : AppSpacing.sm;

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final tech in visible)
          TechnologyChip(technology: tech, density: density),
        if (overflow > 0) _OverflowBadge(count: overflow, density: density),
      ],
    );
  }
}

class _OverflowBadge extends StatelessWidget {
  const _OverflowBadge({required this.count, required this.density});

  final int count;
  final TechnologyChipDensity density;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final padding = density == TechnologyChipDensity.compact
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 5);

    return Semantics(
      label: count == 1 ? '1 more technology' : '$count more technologies',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.line),
          ),
          child: Padding(
            padding: padding,
            child: Text(
              '+$count',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
