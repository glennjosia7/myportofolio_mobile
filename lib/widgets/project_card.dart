import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';

enum ItemCardVariant { featured, companion, compact }

class ItemHomepage {
  final String name;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final ItemCardVariant variant;

  final Widget? destination;
  final bool requiresLogin;
  final Future<void> Function(BuildContext)? onPressed;

  const ItemHomepage(
    this.name,
    this.icon,
    this.color, {
    this.subtitle,
    this.variant = ItemCardVariant.compact,
    this.destination,
    this.requiresLogin = false,
    this.onPressed,
  });
}

class ItemCard extends StatefulWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  bool _busy = false;

  Future<void> _handleTap() async {
    if (_busy) return;
    _busy = true;
    try {
      final item = widget.item;
      final action = item.onPressed;
      if (action != null) {
        await action(context);
        return;
      }
      if (item.requiresLogin && !await ensureLoggedIn(context)) return;
      if (!mounted) return;
      final destination = item.destination;
      if (destination != null) {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => destination),
        );
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Selected ${item.name}.')));
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.item.variant) {
      ItemCardVariant.featured => _buildFeatured(context),
      ItemCardVariant.companion => _buildCompanion(context),
      ItemCardVariant.compact => _buildCompact(context),
    };
  }

  Widget _buildFeatured(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;
    return FocusRingCard(
      onTap: _handleTap,
      borderRadius: AppRadius.lg,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.surfaceRaised, AppColors.surface],
      ),
      borderColor: AppColors.glassEdgeTeal,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(item.icon, color: item.color, size: 22),
                const Spacer(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.glassActivePill,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.glassEdgeTeal),
                  ),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      AppIcons.arrowRight,
                      size: 17,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(item.name, style: textTheme.headlineMedium),
            if (item.subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(item.subtitle!, style: textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompanion(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;
    return FocusRingCard(
      onTap: _handleTap,
      borderRadius: AppRadius.lg,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 22),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: textTheme.titleMedium),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(item.subtitle!, style: textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(AppIcons.chevronRight, color: AppColors.muted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;
    return FocusRingCard(
      onTap: _handleTap,
      borderRadius: AppRadius.md,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Icon(item.icon, color: item.color, size: 18),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  item.name,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
