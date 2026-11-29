import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';

/// Renders a local SVG brand mark for known technologies or a neutral Lucide fallback.
class TechnologyIcon extends StatelessWidget {
  const TechnologyIcon({
    required this.technology,
    this.size = 18,
    this.decorative = true,
    this.bundle,
    super.key,
  });

  final ResolvedTechnology technology;
  final double size;
  final bool decorative;
  final AssetBundle? bundle;

  Widget _buildFallback() {
    final icon = SizedBox.square(
      dimension: size,
      child: Center(
        child: Icon(AppIcons.code, size: size * 0.86, color: AppColors.accent),
      ),
    );
    if (decorative) return ExcludeSemantics(child: icon);
    return Semantics(
      label: technology.displayLabel,
      child: ExcludeSemantics(child: icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final def = technology.definition;
    if (def == null) return _buildFallback();

    final innerSize = def.lightBacking ? (size - 3).clamp(10.0, size) : size;
    Widget svg = SvgPicture.asset(
      def.assetPath,
      bundle: bundle,
      width: innerSize,
      height: innerSize,
      fit: BoxFit.contain,
      excludeFromSemantics: decorative,
      semanticsLabel: decorative ? null : technology.displayLabel,
      colorFilter: def.darkSurfaceColor == null
          ? null
          : ColorFilter.mode(def.darkSurfaceColor!, BlendMode.srcIn),
      placeholderBuilder: (_) => SizedBox.square(dimension: innerSize),
      errorBuilder: (_, _, _) => _buildFallback(),
    );

    if (def.lightBacking) {
      svg = DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFEAF1F8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: svg),
        ),
      );
    } else {
      svg = SizedBox.square(
        dimension: size,
        child: Center(child: svg),
      );
    }

    return svg;
  }
}
