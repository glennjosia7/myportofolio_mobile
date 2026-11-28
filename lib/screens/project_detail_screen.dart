import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});

  final Project project;

  Future<void> _copyText(
    BuildContext context,
    String text,
    String notice,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(notice)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = AppLayout.horizontalPadding(MediaQuery.sizeOf(context).width);
    final image = Uri.tryParse(project.projectImageUrl);
    final safeImage =
        image != null &&
        image.host.isNotEmpty &&
        (image.scheme == 'http' || image.scheme == 'https');
    final invalidImage = !safeImage && project.projectImageUrl.isNotEmpty;
    final techTags = parseTechTags(project.techStack);

    return Scaffold(
      body: AtmosphericCanvas(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  hPad,
                  AppSpacing.md,
                  hPad,
                  AppSpacing.sm,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.maxDetailWidth,
                    ),
                    child: Row(
                      children: [
                        GlassIconButton(
                          icon: AppIcons.back,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              'Project details',
                              style: textTheme.titleLarge,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SelectionArea(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      hPad,
                      AppSpacing.sm,
                      hPad,
                      AppSpacing.xxl,
                    ),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppLayout.maxDetailWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (safeImage) ...[
                                _ImageProjectHero(
                                  imageUrl: image.toString(),
                                  title: project.title,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    project.title,
                                    style: textTheme.headlineLarge,
                                  ),
                                ),
                              ] else ...[
                                _EditorialProjectCover(
                                  title: project.title,
                                  notice: invalidImage
                                      ? 'Invalid image URL.'
                                      : null,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xl),
                              Text(
                                'Overview',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                project.description,
                                style: textTheme.bodyLarge?.copyWith(
                                  height: 1.6,
                                ),
                              ),
                              if (techTags.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AppSpacing.xl,
                                  ),
                                  child: Divider(),
                                ),
                                Text(
                                  'Technology',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: [
                                    for (final tag in techTags)
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm,
                                          ),
                                          border: Border.all(
                                            color: AppColors.line,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.md,
                                            vertical: AppSpacing.sm,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            spacing: 6,
                                            children: [
                                              const Icon(
                                                AppIcons.code,
                                                size: 14,
                                                color: AppColors.accent,
                                              ),
                                              Flexible(
                                                child: Text(
                                                  tag,
                                                  style: textTheme.labelMedium,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                              if (project.projectUrl.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AppSpacing.xl,
                                  ),
                                  child: Divider(),
                                ),
                                Text(
                                  'Project link',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.lg,
                                    ),
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSpacing.base,
                                      AppSpacing.md,
                                      AppSpacing.sm,
                                      AppSpacing.md,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      spacing: AppSpacing.md,
                                      children: [
                                        const Icon(
                                          AppIcons.link,
                                          size: 18,
                                          color: AppColors.accent,
                                        ),
                                        Expanded(
                                          child: Text(
                                            project.projectUrl,
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: AppColors.accent,
                                                ),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Copy project URL',
                                          icon: const Icon(
                                            AppIcons.copy,
                                            size: 18,
                                            color: AppColors.muted,
                                          ),
                                          onPressed: () => _copyText(
                                            context,
                                            project.projectUrl,
                                            'Project URL copied.',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageProjectHero extends StatelessWidget {
  const _ImageProjectHero({required this.imageUrl, required this.title});

  final String imageUrl;
  final String title;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.glassEdgeTop),
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            semanticLabel: 'Image for $title',
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (_, _, _) => _EditorialProjectCover(
              title: title,
              compact: true,
              notice: 'Image could not be loaded.',
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorialProjectCover extends StatelessWidget {
  const _EditorialProjectCover({
    required this.title,
    this.compact = false,
    this.notice,
  });

  final String title;
  final bool compact;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final monogram = projectMonogram(title);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.coverTop, AppColors.coverBottom],
          ),
          border: Border.all(color: AppColors.glassEdgeTop),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.82, -0.78),
                      radius: 1.15,
                      colors: [Color(0x2E36C2AE), Color(0x00091B2E)],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: AppSpacing.xl,
              top: AppSpacing.lg,
              child: ExcludeSemantics(
                child: Text(
                  monogram,
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 56,
                    letterSpacing: -2,
                    color: AppColors.ink.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: compact ? 112 : 164),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.glassActivePill,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.glassEdgeTeal),
                          ),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              AppIcons.projects,
                              size: 19,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                        if (notice != null) ...[
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(notice!, style: textTheme.bodySmall),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xl),
                    if (!compact)
                      Semantics(
                        header: true,
                        child: Text(title, style: textTheme.headlineLarge),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
