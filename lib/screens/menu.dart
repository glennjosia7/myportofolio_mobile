import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/certification_form.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/floating_nav_dock.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  final String npm = '2506614712';
  final String nama = 'Glenn Josia Devano';
  final String kelas = 'PBP F';

  final List<ItemHomepage> items = const [
    ItemHomepage(
      'Projects',
      AppIcons.projects,
      AppColors.accent,
      subtitle: 'Selected work and experiments',
      variant: ItemCardVariant.featured,
      destination: ProjectListScreen(),
    ),
    ItemHomepage(
      'Certifications',
      AppIcons.certifications,
      AppColors.accent,
      subtitle: 'Credentials and achievements',
      variant: ItemCardVariant.companion,
      destination: CertificationListScreen(),
    ),
    ItemHomepage(
      'Add Project',
      AppIcons.addProject,
      AppColors.accent,
      variant: ItemCardVariant.compact,
      destination: ProjectFormPage(),
      requiresLogin: true,
    ),
    ItemHomepage(
      'Add Certification',
      AppIcons.addCertification,
      AppColors.accent,
      variant: ItemCardVariant.compact,
      destination: CertificationFormPage(),
      requiresLogin: true,
    ),
  ];

  Widget _buildHeader(BuildContext context, bool isLoggedIn) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Builder(
          builder: (scaffoldContext) => GlassIconButton(
            icon: AppIcons.menu,
            tooltip: 'Open navigation menu',
            onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'MyPortfolio',
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge,
                ),
              ),
              Text(
                '.',
                style: textTheme.titleLarge?.copyWith(color: AppColors.accent),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        GlassIconButton(
          icon: isLoggedIn ? AppIcons.signOut : AppIcons.signIn,
          tooltip: isLoggedIn ? 'Sign out' : 'Sign in',
          accent: isLoggedIn,
          onPressed: () {
            if (isLoggedIn) {
              signOut(context);
            } else {
              ensureLoggedIn(context);
            }
          },
        ),
      ],
    );
  }

  Widget _buildPortraitImage(BuildContext context, {required bool split}) {
    final alignment = split
        ? const Alignment(0, 0.38)
        : const Alignment(0, 0.15);
    final image = Image.asset(
      'assets/img/profile.png',
      fit: BoxFit.cover,
      // Frame Glenn's head and jacket while cropping out the overhead screen.
      alignment: alignment,
      semanticLabel: 'Portrait of $nama',
      errorBuilder: (_, _, _) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surfaceElevated, AppColors.surface],
          ),
        ),
        child: Center(
          child: Text(
            'GJ',
            style: Theme.of(context).textTheme.displaySmall
                ?.copyWith(color: AppColors.accent),
          ),
        ),
      ),
    );
    if (!split) return image;
    return ClipRect(
      child: Transform.scale(scale: 1.45, alignment: alignment, child: image),
    );
  }

  Widget _buildIdentityCopy(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(nama, style: textTheme.displaySmall),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Information Systems',
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text('Universitas Indonesia', style: textTheme.bodySmall),
      ],
    );
  }

  Widget _buildHero(BuildContext context, double maxWidth, double textScale) {
    final textTheme = Theme.of(context).textTheme;
    final splitLayout = maxWidth >= 660 && textScale <= 1.35;

    if (splitLayout) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          color: AppColors.surface,
          border: Border.all(color: AppColors.glassEdgeTop),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildIdentityCopy(textTheme),
                        const SizedBox(height: AppSpacing.xl),
                        Wrap(
                          spacing: AppSpacing.xl,
                          runSpacing: AppSpacing.md,
                          children: [
                            InfoCard(
                              title: 'NPM',
                              content: npm,
                              tabularNumbers: true,
                            ),
                            InfoCard(title: 'Class', content: kelas),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 240,
                  height: 215,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPortraitImage(context, split: true),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [AppColors.surface, Color(0x000D2236)],
                            stops: [0.0, 0.34],
                          ),
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x66071525), Color(0x00071525)],
                            stops: [0.0, 0.32],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final heroImageHeight = (maxWidth * 0.44).clamp(150.0, 196.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        color: AppColors.surface,
        border: Border.all(color: AppColors.glassEdgeTop),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: heroImageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildPortraitImage(context, split: false),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xBD071525),
                          Color(0x1A071525),
                          Color(0x990D2236),
                          AppColors.surface,
                        ],
                        stops: [0.0, 0.28, 0.72, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIdentityCopy(textTheme),
                  const SizedBox(height: AppSpacing.base),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.xl,
                    runSpacing: AppSpacing.md,
                    children: [
                      InfoCard(
                        title: 'NPM',
                        content: npm,
                        tabularNumbers: true,
                      ),
                      InfoCard(title: 'Class', content: kelas),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionFooter(BuildContext context, bool isLoggedIn) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.sm,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isLoggedIn ? AppColors.accent : AppColors.muted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  isLoggedIn ? 'Signed in' : 'Guest',
                  style: textTheme.bodySmall?.copyWith(
                    color: isLoggedIn ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: () {
                if (isLoggedIn) {
                  signOut(context);
                } else {
                  ensureLoggedIn(context);
                }
              },
              icon: Icon(
                isLoggedIn ? AppIcons.signOut : AppIcons.signIn,
                size: 16,
              ),
              label: Text(isLoggedIn ? 'Sign out' : 'Sign in'),
              style: TextButton.styleFrom(
                foregroundColor: isLoggedIn
                    ? AppColors.errorText
                    : AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final hPad = AppLayout.horizontalPadding(viewportWidth);
    final bottomPadding =
        AppSpacing.dockClearance + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      drawer: const LeftDrawer(),
      bottomNavigationBar: const FloatingNavDock(current: NavTab.home),
      body: AtmosphericCanvas(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              hPad,
              AppSpacing.md,
              hPad,
              bottomPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.maxHomeWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;
                    final widePortfolio =
                        constraints.maxWidth >= 660 && textScale <= 1.35;
                    final stackManage =
                        constraints.maxWidth < 380 || textScale > 1.35;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(context, isLoggedIn),
                        const SizedBox(height: AppSpacing.lg),
                        _buildHero(context, constraints.maxWidth, textScale),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Portfolio',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (widePortfolio)
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 7, child: ItemCard(items[0])),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(flex: 5, child: ItemCard(items[1])),
                              ],
                            ),
                          )
                        else ...[
                          ItemCard(items[0]),
                          const SizedBox(height: AppSpacing.md),
                          ItemCard(items[1]),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Manage',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (stackManage) ...[
                          ItemCard(items[2]),
                          const SizedBox(height: AppSpacing.sm),
                          ItemCard(items[3]),
                        ] else
                          Row(
                            children: [
                              Expanded(child: ItemCard(items[2])),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(child: ItemCard(items[3])),
                            ],
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        _buildSessionFooter(context, isLoggedIn),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String title;
  final String content;
  final bool tabularNumbers;

  const InfoCard({
    super.key,
    required this.title,
    required this.content,
    this.tabularNumbers = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final features = tabularNumbers
        ? const [FontFeature.tabularFigures()]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 2),
        Text(
          content,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: features,
          ),
        ),
      ],
    );
  }
}
