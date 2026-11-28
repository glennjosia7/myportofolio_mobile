import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

final _openLogins = Expando<bool>('loginPrompt');

Future<bool> ensureLoggedIn(BuildContext context) async {
  final auth = context.read<AuthState>();
  if (auth.isLoggedIn) return true;
  final navigator = Navigator.of(context);
  if (_openLogins[navigator] == true) return false;
  _openLogins[navigator] = true;
  try {
    final result = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    return result == true && auth.isLoggedIn;
  } finally {
    _openLogins[navigator] = false;
  }
}

Future<void> signOut(BuildContext context) async {
  final auth = context.read<AuthState>();
  final messenger = ScaffoldMessenger.of(context);
  if (!auth.isLoggedIn) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('You are not signed in.')));
    return;
  }
  var message = 'You have signed out.';
  try {
    await auth.logout();
  } on ApiException {
    message =
        'Signed out locally. Server token revocation could not be confirmed.';
  }
  if (messenger.mounted) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
