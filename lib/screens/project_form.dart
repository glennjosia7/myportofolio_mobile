import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_success_dialog.dart';
import 'package:myportofolio_mobile/widgets/technology_chip.dart';
import 'package:provider/provider.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.fromList = false});

  final bool fromList;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _stack = TextEditingController();
  final _url = TextEditingController();
  final _imageUrl = TextEditingController();
  bool _submitting = false;
  bool _createdAny = false;

  @override
  void dispose() {
    for (final field in [_title, _description, _stack, _url, _imageUrl]) {
      field.dispose();
    }
    super.dispose();
  }

  String? _validateUrl(String? value, int limit) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (text.runes.length > limit) {
      return 'URL must be at most $limit characters.';
    }
    final uri = Uri.tryParse(text);
    if (uri == null ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme) ||
        RegExp(r'[\s\\]|%(?![0-9a-fA-F]{2})').hasMatch(text)) {
      return 'Enter a valid HTTP or HTTPS URL.';
    }
    return null;
  }

  Widget _field({
    required String id,
    required String label,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    String? helperText,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) => TextFormField(
    key: Key(id),
    controller: controller,
    enabled: !_submitting,
    maxLines: maxLines,
    keyboardType: keyboardType,
    decoration: InputDecoration(
      labelText: label,
      helperText: helperText,
      helperMaxLines: 4,
      alignLabelWithHint: maxLines > 1,
      errorMaxLines: 4,
    ),
    validator: validator,
  );

  Future<void> _saveForm() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final draft = Project(
      title: _title.text.trim(),
      description: _description.text.trim(),
      techStack: _stack.text.trim(),
      projectUrl: _url.text.trim(),
      projectImageUrl: _imageUrl.text.trim(),
    );
    setState(() => _submitting = true);
    String? token;
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      token = auth.token;
      if (token == null) return;
      final project = await api.createProject(draft, token: token);
      if (!mounted) return;
      _createdAny = true;
      _formKey.currentState!.reset();
      for (final field in [_title, _description, _stack, _url, _imageUrl]) {
        field.clear();
      }
      setState(() => _submitting = false);

      final metadata = <SuccessMetadataRow>[
        if (project.projectUrl.isNotEmpty)
          SuccessMetadataRow(
            label: 'Project URL',
            value: project.projectUrl,
            accentValue: true,
          ),
        if (project.projectImageUrl.isNotEmpty)
          SuccessMetadataRow(
            label: 'Image URL',
            value: project.projectImageUrl,
          ),
      ];

      final openList = await showDialog<bool>(
        context: context,
        builder: (_) => PortfolioSuccessDialog(
          heading: 'Project added',
          subtitle: 'Your portfolio has been updated.',
          itemTitle: project.title,
          itemSubtitle: project.description,
          technologies: resolveTechStack(project.techStack),
          metadata: metadata,
          primaryActionLabel: 'View Projects',
        ),
      );
      if (openList == true && mounted) {
        if (widget.fromList) {
          Navigator.pop(context, true);
        } else {
          await Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute(builder: (_) => const ProjectListScreen()),
          );
        }
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401 && token != null) auth.invalidate(token);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted && _submitting) setState(() => _submitting = false);
    }
  }

  String? _required(String? value, String label, {int? limit}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required.';
    if (limit != null && text.runes.length > limit) {
      return '$label must be at most $limit characters.';
    }
    return null;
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
                                'Add Project',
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
                          child: Column(
                            spacing: AppSpacing.base,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Add a project to your portfolio.',
                                style: textTheme.bodyMedium,
                              ),
                              Text(
                                'Details',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              _field(
                                id: 'projectNameField',
                                label: 'Project Title',
                                controller: _title,
                                validator: (value) => _required(
                                  value,
                                  'Project Title',
                                  limit: 255,
                                ),
                              ),
                              _field(
                                id: 'descriptionField',
                                label: 'Description',
                                controller: _description,
                                maxLines: 5,
                                validator: (value) =>
                                    _required(value, 'Description'),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _field(
                                    id: 'technologiesField',
                                    label: 'Tech Stack',
                                    controller: _stack,
                                    helperText: 'Separate technologies with commas (e.g., Python, JavaScript, Rust)',
                                    validator: (value) => _required(
                                      value,
                                      'Tech Stack',
                                      limit: 255,
                                    ),
                                  ),
                                  ValueListenableBuilder<TextEditingValue>(
                                    valueListenable: _stack,
                                    builder: (context, value, _) {
                                      final detected = resolveTechStack(
                                        value.text,
                                      );
                                      if (detected.isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppSpacing.sm,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Text(
                                              'Detected technologies',
                                              style: textTheme.bodySmall,
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            TechnologyChipWrap(
                                              technologies: detected,
                                              density: TechnologyChipDensity
                                                  .standard,
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const Divider(),
                              Text(
                                'Links',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                              _field(
                                id: 'projectLinkField',
                                label: 'Project URL (optional)',
                                controller: _url,
                                keyboardType: TextInputType.url,
                                validator: (value) => _validateUrl(value, 200),
                              ),
                              _field(
                                id: 'projectImageField',
                                label: 'Image URL (optional)',
                                controller: _imageUrl,
                                keyboardType: TextInputType.url,
                                validator: (value) => _validateUrl(value, 500),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              FilledButton(
                                key: const Key('saveButton'),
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
