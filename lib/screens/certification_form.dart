import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_success_dialog.dart';
import 'package:provider/provider.dart';

class CertificationFormPage extends StatefulWidget {
  const CertificationFormPage({super.key, this.fromList = false});

  final bool fromList;

  @override
  State<CertificationFormPage> createState() => _CertificationFormPageState();
}

class _CertificationFormPageState extends State<CertificationFormPage> {
  static final _invalidUrlCharacters = RegExp(r'[\s\\]|%(?![0-9a-fA-F]{2})');
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _organizationController = TextEditingController();
  final _credentialIdController = TextEditingController();
  final _credentialUrlController = TextEditingController();
  final _issueDateKey = GlobalKey<FormFieldState<DateTime>>();
  final _expirationDateKey = GlobalKey<FormFieldState<DateTime>>();
  bool _submitting = false;
  bool _createdAny = false;

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _organizationController,
      _credentialIdController,
      _credentialUrlController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> _pickDate(FormFieldState<DateTime> field, String label) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = await showDatePicker(
      context: context,
      helpText: label,
      initialDate:
          field.value ?? _issueDateKey.currentState?.value ?? DateTime.now(),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (selected != null && field.mounted) {
      field.didChange(selected);
    }
  }

  Future<void> _saveForm() async {
    final form = _formKey.currentState;
    if (_submitting || form == null || !form.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    final issuedOn = _issueDateKey.currentState!.value!;
    final expiresOn = _expirationDateKey.currentState!.value;
    final draft = Certification(
      name: _nameController.text.trim(),
      issuingOrganization: _organizationController.text.trim(),
      issueDate: _formatApiDate(issuedOn),
      expirationDate: expiresOn == null ? null : _formatApiDate(expiresOn),
      credentialId: _credentialIdController.text.trim(),
      credentialUrl: _credentialUrlController.text.trim(),
    );

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    setState(() => _submitting = true);
    String? token;
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      token = auth.token;
      if (token == null) return;
      final created = await api.createCertification(draft, token: token);
      if (!mounted) return;
      _createdAny = true;
      for (final controller in [
        _nameController,
        _organizationController,
        _credentialIdController,
        _credentialUrlController,
      ]) {
        controller.clear();
      }
      form.reset();
      setState(() => _submitting = false);

      final expirationLabel = created.expirationDate == null
          ? 'No expiration'
          : formatDisplayDate(created.expirationDate!);
      final openList = await showDialog<bool>(
        context: context,
        builder: (_) => PortfolioSuccessDialog(
          heading: 'Certification added',
          subtitle: 'Your portfolio has been updated.',
          itemTitle: created.name,
          itemSubtitle: created.issuingOrganization,
          accentItemSubtitle: true,
          metadata: [
            SuccessMetadataRow(
              label: 'Credential ID',
              value: created.credentialId,
              tabularNumbers: true,
            ),
            SuccessMetadataRow(
              label: 'Issue Date',
              value: formatDisplayDate(created.issueDate),
              tabularNumbers: true,
            ),
            SuccessMetadataRow(
              label: 'Expiration Date',
              value: expirationLabel,
              tabularNumbers: true,
            ),
            SuccessMetadataRow(
              label: 'Credential URL',
              value: created.credentialUrl,
              accentValue: true,
            ),
          ],
          primaryActionLabel: 'View Certifications',
        ),
      );
      if (openList == true && mounted) {
        if (widget.fromList) {
          Navigator.pop(context, true);
        } else {
          await Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute(builder: (_) => const CertificationListScreen()),
          );
        }
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401 && token != null) {
        auth.invalidate(token);
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
        await ensureLoggedIn(context);
        return;
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted && _submitting) setState(() => _submitting = false);
    }
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    bool isUrl = false,
  }) {
    final maxLength = isUrl ? 200 : 255;
    return TextFormField(
      controller: controller,
      enabled: !_submitting,
      decoration: InputDecoration(labelText: label, errorMaxLines: 4),
      keyboardType: isUrl ? TextInputType.url : TextInputType.text,
      textInputAction: isUrl ? TextInputAction.done : TextInputAction.next,
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return '$label is required.';
        if (text.runes.length > maxLength) {
          return '$label must be at most $maxLength characters.';
        }
        if (isUrl) {
          final uri = Uri.tryParse(text);
          if (uri == null ||
              (uri.scheme != 'http' && uri.scheme != 'https') ||
              uri.host.isEmpty ||
              _invalidUrlCharacters.hasMatch(text)) {
            return 'Enter a valid HTTP or HTTPS URL.';
          }
        }
        return null;
      },
    );
  }

  Widget _dateField({
    required GlobalKey<FormFieldState<DateTime>> key,
    required String label,
    required IconData icon,
    required FormFieldValidator<DateTime> validator,
    bool optional = false,
  }) {
    return FormField<DateTime>(
      key: key,
      validator: validator,
      builder: (field) => _DateFieldControl(
        label: label,
        icon: icon,
        date: field.value,
        errorText: field.errorText,
        enabled: !_submitting,
        optional: optional,
        onPick: () => _pickDate(field, label),
        onClear: () => field.didChange(null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = AppLayout.horizontalPadding(MediaQuery.sizeOf(context).width);
    final canPop = Navigator.canPop(context);

    return PopScope(
      canPop: !_submitting && !_createdAny,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_submitting) {
          Navigator.pop(context, _createdAny);
        }
      },
      child: Scaffold(
        drawer: _submitting ? null : const LeftDrawer(),
        drawerEnableOpenDragGesture: !_submitting,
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
                        maxWidth: AppLayout.maxFormWidth,
                      ),
                      child: Row(
                        children: [
                          if (canPop) ...[
                            GlassIconButton(
                              icon: AppIcons.back,
                              tooltip: 'Back',
                              onPressed: _submitting
                                  ? null
                                  : () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                'Add Certification',
                                style: textTheme.titleLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Builder(
                            builder: (scaffoldContext) => GlassIconButton(
                              icon: AppIcons.menu,
                              tooltip: 'Open navigation menu',
                              onPressed: _submitting
                                  ? null
                                  : () =>
                                        Scaffold.of(scaffoldContext)
                                            .openDrawer(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      hPad,
                      AppSpacing.sm,
                      hPad,
                      AppSpacing.formBottomInset,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppLayout.maxFormWidth,
                        ),
                        child: Form(
                          key: _formKey,
                          autovalidateMode:
                              AutovalidateMode.onUserInteractionIfError,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppSpacing.base,
                            children: [
                              Text(
                                'Add a credential to your portfolio.',
                                style: textTheme.bodyMedium,
                              ),
                              Text(
                                'Details',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              _textField(
                                label: 'Certification Name',
                                controller: _nameController,
                              ),
                              _textField(
                                label: 'Issuing Organization',
                                controller: _organizationController,
                              ),
                              const Divider(),
                              Text(
                                'Verification',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              _textField(
                                label: 'Credential ID',
                                controller: _credentialIdController,
                              ),
                              _textField(
                                label: 'Credential URL',
                                controller: _credentialUrlController,
                                isUrl: true,
                              ),
                              const Divider(),
                              Text(
                                'Dates',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              _dateField(
                                key: _issueDateKey,
                                label: 'Issue Date',
                                icon: AppIcons.issueDate,
                                validator: (date) => date == null
                                    ? 'Issue Date is required.'
                                    : null,
                              ),
                              _dateField(
                                key: _expirationDateKey,
                                label: 'Expiration Date (optional)',
                                icon: AppIcons.expirationDate,
                                optional: true,
                                validator: (date) {
                                  final issuedOn =
                                      _issueDateKey.currentState?.value;
                                  if (date != null &&
                                      issuedOn != null &&
                                      date.isBefore(issuedOn)) {
                                    return 'Expiration Date cannot be earlier than Issue Date.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              FilledButton(
                                onPressed: _submitting ? null : _saveForm,
                                child: Text(_submitting ? 'Saving...' : 'Save'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateFieldControl extends StatefulWidget {
  const _DateFieldControl({
    required this.label,
    required this.icon,
    required this.date,
    required this.errorText,
    required this.enabled,
    required this.optional,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final IconData icon;
  final DateTime? date;
  final String? errorText;
  final bool enabled;
  final bool optional;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  State<_DateFieldControl> createState() => _DateFieldControlState();
}

class _DateFieldControlState extends State<_DateFieldControl> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: widget.enabled ? widget.onPick : null,
            onFocusChange: (value) => setState(() => _focused = value),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              side: BorderSide.none,
            ),
            child: InputDecorator(
              isFocused: _focused,
              decoration: InputDecoration(
                enabled: widget.enabled,
                labelText: widget.label,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                suffixIcon: Icon(
                  widget.icon,
                  size: 19,
                  color: widget.enabled ? AppColors.accent : AppColors.muted,
                ),
                errorText: widget.errorText,
                errorMaxLines: 4,
              ),
              child: Text(
                widget.date == null
                    ? 'Select date'
                    : MaterialLocalizations.of(context)
                          .formatShortDate(widget.date!),
                style: textTheme.bodyLarge?.copyWith(
                  color: widget.date == null ? AppColors.muted : AppColors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
        if (widget.optional && widget.date != null)
          IconButton(
            tooltip: 'Clear expiration date',
            icon: const Icon(AppIcons.clear, color: AppColors.muted),
            onPressed: widget.enabled ? widget.onClear : null,
          ),
      ],
    );
  }
}
