import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/screens/certification_detail_screen.dart';
import 'package:myportofolio_mobile/screens/certification_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/floating_nav_dock.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/state_views.dart';
import 'package:provider/provider.dart';

class CertificationListScreen extends StatefulWidget {
  const CertificationListScreen({super.key});

  @override
  State<CertificationListScreen> createState() =>
      _CertificationListScreenState();
}

class _CertificationListScreenState extends State<CertificationListScreen> {
  late Future<List<Certification>> _certifications;
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    _certifications = context.read<ApiClient>().getCertifications();
  }

  Future<void> _refresh() async {
    final next = context.read<ApiClient>().getCertifications();
    setState(() {
      _certifications = next;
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
          builder: (_) => const CertificationFormPage(fromList: true),
        ),
      );
      if (created == true && mounted) {
        await _refresh();
      }
    } finally {
      _navigating = false;
    }
  }

  Future<void> _openDetail(Certification certification) async {
    if (_navigating) return;
    _navigating = true;
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              CertificationDetailScreen(certification: certification),
        ),
      );
    } finally {
      _navigating = false;
    }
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
      bottomNavigationBar: const FloatingNavDock(
        current: NavTab.certifications,
      ),
      body: AtmosphericCanvas(
        child: SafeArea(
          bottom: false,
          child: FutureBuilder<List<Certification>>(
            future: _certifications,
            builder: (context, snapshot) {
              final loading =
                  snapshot.connectionState != ConnectionState.done &&
                  !snapshot.hasData;
              final certifications = snapshot.hasData ? snapshot.data! : null;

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
                                (certifications?.length ?? 0) > 1;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildTopBar(context),
                                const SizedBox(height: AppSpacing.lg),
                                _buildHeader(textTheme, certifications?.length),
                                const SizedBox(height: AppSpacing.lg),
                                if (loading)
                                  const ListLoadingView(
                                    label: 'Loading certifications...',
                                  )
                                else if (snapshot.hasError)
                                  ErrorStateView(
                                    title: 'Unable to load certifications',
                                    message: snapshot.error is ApiException
                                        ? (snapshot.error as ApiException)
                                              .message
                                        : 'Could not load certifications. Please try again.',
                                    onRetry: _refresh,
                                  )
                                else if (certifications == null ||
                                    certifications.isEmpty)
                                  EmptyStateView(
                                    icon: AppIcons.certifications,
                                    title: 'No certifications yet',
                                    subtitle: 'Add a certification or pull down to refresh.',
                                    action: FilledButton.icon(
                                      onPressed: _openCreateForm,
                                      icon: const Icon(
                                        AppIcons.addCertification,
                                        size: 17,
                                      ),
                                      label: const Text('Add Certification'),
                                    ),
                                  )
                                else if (twoCol)
                                  _buildGrid(textTheme, certifications)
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
                                          for (final item in certifications)
                                            _buildCertificationCard(
                                              textTheme,
                                              item,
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
          tooltip: 'Add Certification',
          accent: true,
          onPressed: _openCreateForm,
        ),
      ],
    );
  }

  Widget _buildHeader(TextTheme textTheme, int? count) {
    final subtitle = count == null || count == 0
        ? 'Credentials and achievements'
        : count == 1
        ? '1 certification'
        : '$count certifications';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Certifications', style: textTheme.headlineLarge),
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

  Widget _buildGrid(TextTheme textTheme, List<Certification> certifications) {
    final rows = <Widget>[];
    for (var i = 0; i < certifications.length; i += 2) {
      final hasSecond = i + 1 < certifications.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildCertificationCard(textTheme, certifications[i]),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: hasSecond
                    ? _buildCertificationCard(textTheme, certifications[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(spacing: AppSpacing.md, children: rows);
  }

  Widget _buildCertificationCard(
    TextTheme textTheme,
    Certification certification,
  ) {
    final issued = formatDisplayDate(certification.issueDate);
    final validity = certification.expirationDate == null
        ? 'Issued $issued, no expiration'
        : 'Issued $issued, expires ${formatDisplayDate(certification.expirationDate!)}';
    return FocusRingCard(
      onTap: () => _openDetail(certification),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                AppIcons.certifications,
                color: AppColors.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(certification.name, style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    certification.issuingOrganization,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          AppIcons.issueDate,
                          size: 14,
                          color: AppColors.muted,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          validity,
                          style: textTheme.bodySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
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
    );
  }
}
