import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/floating_nav_dock.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/state_views.dart';
import 'package:myportofolio_mobile/widgets/technology_chip.dart';
import 'package:provider/provider.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  late Future<List<Project>> _projects;
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    _projects = context.read<ApiClient>().getProjects();
  }

  Future<void> _refresh() async {
    final next = context.read<ApiClient>().getProjects();
    setState(() {
      _projects = next;
    });
    try {
      await next;
    } on ApiException {
      // FutureBuilder presents the error and retry action.
    }
  }

  Future<void> _openCreateForm() async {
    if (_navigating) return;
    _navigating = true;
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final created = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const ProjectFormPage(fromList: true),
        ),
      );
      if (created == true && mounted) {
        await _refresh();
      }
    } finally {
      _navigating = false;
    }
  }

  Future<void> _openDetail(Project project) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ProjectDetailScreen(project: project),
        ),
      );
    } finally {
      _navigating = false;
    }
  }

  bool _isSafeImageUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.host.isNotEmpty &&
        (uri.scheme == 'http' || uri.scheme == 'https');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = AppLayout.horizontalPadding(MediaQuery.sizeOf(context).width);
    final bottomPadding =
        AppSpacing.dockClearance + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      drawer: const LeftDrawer(),
      bottomNavigationBar: const FloatingNavDock(current: NavTab.projects),
      body: AtmosphericCanvas(
        child: SafeArea(
          bottom: false,
          child: FutureBuilder<List<Project>>(
            future: _projects,
            builder: (context, snapshot) {
              final loading =
                  snapshot.connectionState != ConnectionState.done &&
                  !snapshot.hasData;
              final projects = snapshot.hasData ? snapshot.data! : null;

              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    AppSpacing.md,
                    hPad,
                    bottomPadding,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppLayout.maxHomeWidth,
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final textScale =
                                MediaQuery.textScalerOf(context).scale(14) / 14;
                            final twoCol =
                                constraints.maxWidth >= 660 &&
                                textScale <= 1.35 &&
                                (projects?.length ?? 0) > 1;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildTopBar(context),
                                const SizedBox(height: AppSpacing.lg),
                                _buildHeader(textTheme, projects?.length),
                                const SizedBox(height: AppSpacing.lg),
                                if (loading)
                                  const ListLoadingView(
                                    label: 'Loading projects...',
                                  )
                                else if (snapshot.hasError)
                                  ErrorStateView(
                                    title: 'Unable to load projects',
                                    message: snapshot.error is ApiException
                                        ? (snapshot.error as ApiException)
                                              .message
                                        : 'Could not load projects. Please try again.',
                                    onRetry: _refresh,
                                  )
                                else if (projects == null || projects.isEmpty)
                                  EmptyStateView(
                                    icon: AppIcons.projects,
                                    title: 'No projects yet',
                                    subtitle: 'Add a project or pull down to refresh.',
                                    action: FilledButton.icon(
                                      onPressed: _openCreateForm,
                                      icon: const Icon(
                                        AppIcons.addProject,
                                        size: 17,
                                      ),
                                      label: const Text('Add Project'),
                                    ),
                                  )
                                else if (twoCol)
                                  _buildGrid(context, textTheme, projects)
                                else
                                  Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: AppLayout.maxDetailWidth,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        spacing: AppSpacing.md,
                                        children: [
                                          for (final project in projects)
                                            _buildProjectCard(
                                              context,
                                              textTheme,
                                              project,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Builder(
          builder: (scaffoldContext) => GlassIconButton(
            icon: AppIcons.menu,
            tooltip: 'Open navigation menu',
            onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
          ),
        ),
        const Spacer(),
        GlassIconButton(
          icon: AppIcons.refresh,
          tooltip: 'Refresh',
          onPressed: _refresh,
        ),
        const SizedBox(width: AppSpacing.xs),
        GlassIconButton(
          icon: AppIcons.add,
          tooltip: 'Add Project',
          accent: true,
          onPressed: _openCreateForm,
        ),
      ],
    );
  }

  Widget _buildHeader(TextTheme textTheme, int? count) {
    final subtitle = count == null || count == 0
        ? 'Selected work and experiments'
        : count == 1
        ? '1 project'
        : '$count projects';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Projects', style: textTheme.headlineLarge),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(
    BuildContext context,
    TextTheme textTheme,
    List<Project> projects,
  ) {
    final rows = <Widget>[];
    for (var i = 0; i < projects.length; i += 2) {
      final hasSecond = i + 1 < projects.length;
      final firstHasImage = _isSafeImageUrl(projects[i].projectImageUrl);
      final secondHasImage =
          hasSecond && _isSafeImageUrl(projects[i + 1].projectImageUrl);
      final matchHeight = hasSecond && firstHasImage == secondHasImage;
      final row = Row(
        crossAxisAlignment: matchHeight
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildProjectCard(context, textTheme, projects[i])),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: hasSecond
                ? _buildProjectCard(context, textTheme, projects[i + 1])
                : const SizedBox.shrink(),
          ),
        ],
      );
      rows.add(matchHeight ? IntrinsicHeight(child: row) : row);
    }
    return Column(spacing: AppSpacing.md, children: rows);
  }

  Widget _buildProjectCard(
    BuildContext context,
    TextTheme textTheme,
    Project project,
  ) {
    final hasImage = _isSafeImageUrl(project.projectImageUrl);
    final monogram = projectMonogram(project.title);
    final technologies = resolveTechStack(project.techStack);
    return FocusRingCard(
      onTap: () => _openDetail(project),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasImage)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                project.projectImageUrl,
                fit: BoxFit.cover,
                semanticLabel: 'Preview of ${project.title}',
                errorBuilder: (_, _, _) => DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.coverTop, AppColors.coverBottom],
                    ),
                  ),
                  child: Center(
                    child: ExcludeSemantics(
                      child: Text(
                        monogram,
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.accent.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!hasImage) ...[
                  ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.coverTop, AppColors.coverBottom],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: Text(
                            monogram,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.title, style: textTheme.titleMedium),
                      if (technologies.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        TechnologyChipWrap(
                          technologies: technologies,
                          density: TechnologyChipDensity.compact,
                          maxVisible: 4,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        project.description,
                        style: textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (project.projectUrl.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          spacing: AppSpacing.xs,
                          children: [
                            const Icon(
                              AppIcons.link,
                              size: 14,
                              color: AppColors.muted,
                            ),
                            Expanded(
                              child: Text(
                                project.projectUrl,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.accent,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    AppIcons.chevronRight,
                    color: AppColors.muted,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
