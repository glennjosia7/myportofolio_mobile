import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/technology_chip.dart';

class SuccessMetadataRow {
  const SuccessMetadataRow({
    required this.label,
    required this.value,
    this.accentValue = false,
    this.tabularNumbers = false,
  });

  final String label;
  final String value;
  final bool accentValue;
  final bool tabularNumbers;
}

class PortfolioSuccessDialog extends StatefulWidget {
  const PortfolioSuccessDialog({
    required this.heading,
    required this.subtitle,
    required this.itemTitle,
    required this.primaryActionLabel,
    this.itemSubtitle,
    this.accentItemSubtitle = false,
    this.tags = const [],
    this.technologies = const [],
    this.metadata = const [],
    this.secondaryActionLabel = 'Close',
    super.key,
  });

  final String heading;
  final String subtitle;
  final String itemTitle;
  final String? itemSubtitle;
  final bool accentItemSubtitle;
  final List<String> tags;
  final List<ResolvedTechnology> technologies;
  final List<SuccessMetadataRow> metadata;
  final String primaryActionLabel;
  final String secondaryActionLabel;

  @override
  State<PortfolioSuccessDialog> createState() => _PortfolioSuccessDialogState();
}

class _PortfolioSuccessDialogState extends State<PortfolioSuccessDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = AppMotion.resolve(context, AppMotion.overlay);
    final screenSize = MediaQuery.sizeOf(context);
    final compact = screenSize.width < 360;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    final tight = compact || largeText;
    final hInset = compact ? AppSpacing.md : AppSpacing.lg;
    final dialogPadding = tight ? AppSpacing.lg : AppSpacing.xl;
    final emblemSize = tight ? 44.0 : 52.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: hInset,
        vertical: AppSpacing.xl,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: screenSize.height * 0.86,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
          duration: duration,
          curve: AppMotion.curve,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 10),
              child: Transform.scale(scale: 0.96 + (0.04 * t), child: child),
            ),
          ),
          child: GlassSurface(
            borderRadius: AppRadius.xl,
            blurSigma: 18,
            tintColor: AppColors.glassDockFill,
            borderColor: AppColors.glassEdgeTop,
            elevated: true,
            padding: EdgeInsets.all(dialogPadding),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      radius: const Radius.circular(AppRadius.pill),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(right: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const RadialGradient(
                                    colors: [
                                      Color(0x3D36C2AE),
                                      Color(0x1436C2AE),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: AppColors.glassActiveBorder,
                                  ),
                                ),
                                child: SizedBox(
                                  width: emblemSize,
                                  height: emblemSize,
                                  child: Icon(
                                    AppIcons.check,
                                    color: AppColors.accent,
                                    size: tight ? 20 : 24,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: tight ? AppSpacing.md : AppSpacing.base,
                            ),
                            Semantics(
                              header: true,
                              child: Text(
                                widget.heading,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              widget.subtitle,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                            SizedBox(
                              height: tight ? AppSpacing.base : AppSpacing.lg,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.base),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.itemTitle,
                                      style: textTheme.titleMedium,
                                    ),
                                    if (widget.itemSubtitle != null &&
                                        widget.itemSubtitle!
                                            .trim()
                                            .isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        widget.itemSubtitle!.trim(),
                                        style: widget.accentItemSubtitle
                                            ? textTheme.bodySmall?.copyWith(
                                                color: AppColors.accent,
                                                fontWeight: FontWeight.w500,
                                              )
                                            : textTheme.bodyMedium,
                                      ),
                                    ],
                                    if (widget.technologies.isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.md),
                                      TechnologyChipWrap(
                                        technologies: widget.technologies,
                                        density: TechnologyChipDensity.standard,
                                      ),
                                    ] else if (widget.tags.isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.md),
                                      Wrap(
                                        spacing: AppSpacing.sm,
                                        runSpacing: AppSpacing.sm,
                                        children: [
                                          for (final tag in widget.tags)
                                            DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceRaised,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppRadius.sm,
                                                    ),
                                                border: Border.all(
                                                  color: AppColors.line,
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                child: Text(
                                                  tag,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                        color: AppColors.ink,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                    if (widget.metadata.isNotEmpty) ...[
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: AppSpacing.md,
                                        ),
                                        child: Divider(),
                                      ),
                                      for (
                                        var i = 0;
                                        i < widget.metadata.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const SizedBox(height: AppSpacing.md),
                                        _MetadataEntry(row: widget.metadata[i]),
                                      ],
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (tight)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: Divider(height: 1),
                    ),
                  SizedBox(height: tight ? AppSpacing.md : AppSpacing.lg),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      widget.primaryActionLabel,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.muted,
                    ),
                    child: Text(
                      widget.secondaryActionLabel,
                      textAlign: TextAlign.center,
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

class _MetadataEntry extends StatelessWidget {
  const _MetadataEntry({required this.row});

  final SuccessMetadataRow row;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(row.label, style: textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          row.value,
          style: textTheme.bodyMedium?.copyWith(
            color: row.accentValue ? AppColors.accent : AppColors.ink,
            fontWeight: row.accentValue ? FontWeight.w500 : FontWeight.w400,
            fontFeatures: row.tabularNumbers
                ? const [FontFeature.tabularFigures()]
                : null,
          ),
        ),
      ],
    );
  }
}
