import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() {
  LucideIcons.forceCompileTimeTreeShaking();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({this.apiClient, super.key});

  final ApiClient? apiClient;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (apiClient case final client?)
          Provider<ApiClient>.value(value: client)
        else
          Provider(
            create: (_) => ApiClient(),
            dispose: (_, api) => api.close(),
          ),
        ChangeNotifierProvider(
          create: (context) => AuthState(context.read<ApiClient>()),
        ),
      ],
      child: MaterialApp(
        title: 'MyPortfolio',
        debugShowCheckedModeBanner: false,
        locale: const Locale('en', 'US'),
        theme: buildAppTheme(),
        home: const MyHomePage(),
      ),
    );
  }
}
