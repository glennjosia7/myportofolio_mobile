import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  String _username = '';
  String _password = '';
  bool _submitting = false;
  bool _obscurePassword = true;

  Future<void> _submit() async {
    if (_submitting || !_form.currentState!.validate()) return;
    final auth = context.read<AuthState>();
    setState(() => _submitting = true);
    try {
      await auth.login(_username.trim(), _password);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Navigator.pop(context, true);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = AppLayout.horizontalPadding(MediaQuery.sizeOf(context).width);
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        body: AtmosphericCanvas(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                hPad,
                AppSpacing.md,
                hPad,
                AppSpacing.formBottomInset,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.maxLoginWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          GlassIconButton(
                            icon: AppIcons.back,
                            tooltip: 'Back',
                            onPressed: _submitting
                                ? null
                                : () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: AppSpacing.md),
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
                                  style: textTheme.titleLarge?.copyWith(
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Semantics(
                        header: true,
                        child: Text('Sign in', style: textTheme.headlineLarge),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Sign in to manage projects and certifications.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Form(
                        key: _form,
                        child: Column(
                          spacing: AppSpacing.base,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              enabled: !_submitting,
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                prefixIcon: Icon(
                                  AppIcons.profile,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                              ),
                              textInputAction: TextInputAction.next,
                              onChanged: (value) => _username = value,
                              validator: (value) => (value ?? '').trim().isEmpty
                                  ? 'Username is required.'
                                  : null,
                            ),
                            TextFormField(
                              enabled: !_submitting,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(
                                  AppIcons.lock,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    _obscurePassword
                                        ? AppIcons.eye
                                        : AppIcons.eyeOff,
                                    size: 19,
                                    color: AppColors.muted,
                                  ),
                                  onPressed: _submitting
                                      ? null
                                      : () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                ),
                              ),
                              onChanged: (value) => _password = value,
                              validator: (value) => (value ?? '').isEmpty
                                  ? 'Password is required.'
                                  : null,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              child: _submitting
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.paper,
                                      ),
                                    )
                                  : const Text('Sign in'),
                            ),
                          ],
                        ),
                      ),
                    ],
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
