import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';

class AtmosphericCanvas extends StatelessWidget {
  const AtmosphericCanvas({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.atmosphereTop, AppColors.paper, AppColors.paper],
          stops: [0.0, 0.34, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.85, -0.82),
                  radius: 1.05,
                  colors: [AppColors.atmosphereGlow, Color(0x00071525)],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Falls back to a solid surface when high contrast is enabled or blur is disabled.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.borderRadius = AppRadius.lg,
    this.blurSigma = 18,
    this.tintColor = AppColors.glassFill,
    this.borderColor = AppColors.glassEdgeTop,
    this.borderWidth = 1,
    this.elevated = false,
    this.enableBlur = true,
    this.padding,
    super.key,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color tintColor;
  final Color borderColor;
  final double borderWidth;
  final bool elevated;
  final bool enableBlur;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final useBlur = enableBlur && !highContrast && blurSigma > 0;
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      borderRadius: radius,
      color: highContrast ? AppColors.glassSolidFallback : null,
      gradient: highContrast
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(AppColors.glassEdgeBottom, tintColor),
                tintColor,
                Color.alphaBlend(const Color(0x22040D18), tintColor),
              ],
              stops: const [0.0, 0.38, 1.0],
            ),
      border: Border.all(
        color: highContrast && borderColor != AppColors.accent
            ? AppColors.inputBorder
            : borderColor,
        width: borderWidth,
      ),
    );

    Widget content = DecoratedBox(
      decoration: decoration,
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );

    if (useBlur) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      );
    } else {
      content = ClipRRect(borderRadius: radius, child: content);
    }

    if (!elevated) return content;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: content,
    );
  }
}

class GlassIconButton extends StatefulWidget {
  const GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.accent = false,
    this.enableBlur = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool accent;
  final bool enableBlur;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = _focused
        ? AppColors.accent
        : widget.accent
        ? AppColors.glassEdgeTeal
        : AppColors.glassEdgeTop;

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: widget.onPressed != null,
        child: PressScale(
          enabled: widget.onPressed != null,
          child: GlassSurface(
            borderRadius: AppRadius.pill,
            blurSigma: widget.enableBlur ? 14 : 0,
            enableBlur: widget.enableBlur,
            tintColor: AppColors.glassDockFill,
            borderColor: borderColor,
            borderWidth: _focused ? 2 : 1,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPressed,
                onFocusChange: (value) => setState(() => _focused = value),
                customBorder: const CircleBorder(),
                splashColor: AppColors.accent.withValues(alpha: 0.16),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    widget.icon,
                    size: 20,
                    color: widget.onPressed == null
                        ? AppColors.muted
                        : widget.accent
                        ? AppColors.accent
                        : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FocusRingCard extends StatefulWidget {
  const FocusRingCard({
    required this.onTap,
    required this.child,
    this.borderRadius = AppRadius.lg,
    this.backgroundColor = AppColors.surface,
    this.gradient,
    this.borderColor = AppColors.line,
    this.hoverColor = AppColors.surfaceRaised,
    super.key,
  });

  final VoidCallback onTap;
  final Widget child;
  final double borderRadius;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color borderColor;
  final Color hoverColor;

  @override
  State<FocusRingCard> createState() => _FocusRingCardState();
}

class _FocusRingCardState extends State<FocusRingCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    return PressScale(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: widget.gradient == null ? widget.backgroundColor : null,
          gradient: widget.gradient,
          border: Border.all(
            color: _focused ? AppColors.accent : widget.borderColor,
            width: _focused ? 2 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onFocusChange: (value) => setState(() => _focused = value),
            splashColor: AppColors.accent.withValues(alpha: 0.14),
            hoverColor: widget.hoverColor,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.97,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;
  Offset? _downPosition;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = AppMotion.resolve(context, AppMotion.press);
    return Listener(
      onPointerDown: (event) {
        _downPosition = event.position;
        _setPressed(true);
      },
      onPointerMove: (event) {
        final start = _downPosition;
        if (start != null && (event.position - start).distance > 8) {
          _setPressed(false);
        }
      },
      onPointerUp: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      onPointerCancel: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      child: AnimatedScale(
        scale: (_pressed && !reduceMotion) ? widget.pressedScale : 1.0,
        duration: duration,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}
