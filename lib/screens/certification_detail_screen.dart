import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';

class CertificationDetailScreen extends StatelessWidget {
  const CertificationDetailScreen({required this.certification, super.key});

  final Certification certification;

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
    final issuedDisplay = formatDisplayDate(certification.issueDate);
    final expirationDisplay = certification.expirationDate == null
        ? 'No expiration'
        : formatDisplayDate(certification.expirationDate!);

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
                              'Certification details',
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
                              _CredentialHero(
                                name: certification.name,
                                organization: certification.issuingOrganization,
                                issuedDisplay: issuedDisplay,
                                hasExpiration:
                                    certification.expirationDate != null,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              Text(
                                'Credential record',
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
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _detailRow(
                                        textTheme,
                                        icon: AppIcons.credentialId,
                                        label: 'Credential ID',
                                        value: certification.credentialId,
                                        tabularNumbers: true,
                                        trailing: IconButton(
                                          tooltip: 'Copy credential ID',
                                          icon: const Icon(
                                            AppIcons.copy,
                                            size: 18,
                                            color: AppColors.muted,
                                          ),
                                          onPressed: () => _copyText(
                                            context,
                                            certification.credentialId,
                                            'Credential ID copied.',
                                          ),
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: AppSpacing.base,
                                        ),
                                        child: Divider(),
                                      ),
                                      _detailRow(
                                        textTheme,
                                        icon: AppIcons.issueDate,
                                        label: 'Issue Date',
                                        value: issuedDisplay,
                                        tabularNumbers: true,
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: AppSpacing.base,
                                        ),
                                        child: Divider(),
                                      ),
                                      _detailRow(
                                        textTheme,
                                        icon: AppIcons.expirationDate,
                                        label: 'Expiration Date',
                                        value: expirationDisplay,
                                        tabularNumbers: true,
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: AppSpacing.base,
                                        ),
                                        child: Divider(),
                                      ),
                                      _detailRow(
                                        textTheme,
                                        icon: AppIcons.link,
                                        label: 'Credential URL',
                                        value: certification.credentialUrl,
                                        accentValue: true,
                                        trailing: IconButton(
                                          tooltip: 'Copy credential URL',
                                          icon: const Icon(
                                            AppIcons.copy,
                                            size: 18,
                                            color: AppColors.muted,
                                          ),
                                          onPressed: () => _copyText(
                                            context,
                                            certification.credentialUrl,
                                            'Credential URL copied.',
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

  Widget _detailRow(
    TextTheme textTheme, {
    required IconData icon,
    required String label,
    required String value,
    bool accentValue = false,
    bool tabularNumbers = false,
    Widget? trailing,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.md,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Icon(
          icon,
          size: 18,
          color: accentValue ? AppColors.accent : AppColors.muted,
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(label, style: textTheme.bodySmall),
            Text(
              value,
              style: textTheme.bodyLarge?.copyWith(
                color: accentValue ? AppColors.accent : AppColors.ink,
                fontFeatures: tabularNumbers
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
            ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}

class _CredentialHero extends StatelessWidget {
  const _CredentialHero({
    required this.name,
    required this.organization,
    required this.issuedDisplay,
    required this.hasExpiration,
  });

  final String name;
  final String organization;
  final String issuedDisplay;
  final bool hasExpiration;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
                      center: Alignment(0.85, -0.75),
                      radius: 1.15,
                      colors: [Color(0x2B36C2AE), Color(0x00091B2E)],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.glassActivePill,
                          border: Border.all(color: AppColors.glassEdgeTeal),
                        ),
                        child: const SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            AppIcons.certifications,
                            color: AppColors.accent,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              organization,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              hasExpiration
                                  ? 'Issued $issuedDisplay'
                                  : 'Issued $issuedDisplay, no expiration',
                              style: textTheme.bodySmall?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(name, style: textTheme.headlineMedium),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
