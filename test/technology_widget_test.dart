import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/app_theme.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';
import 'package:myportofolio_mobile/widgets/floating_nav_dock.dart';
import 'package:myportofolio_mobile/widgets/portfolio_success_dialog.dart';
import 'package:myportofolio_mobile/widgets/technology_chip.dart';
import 'package:myportofolio_mobile/widgets/technology_icon.dart';

class _MissingAssetBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) =>
      Future<ByteData>.error(FlutterError('Simulated missing asset: $key'));

  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      Future<String>.error(FlutterError('Simulated missing asset: $key'));
}

void main() {
  testWidgets(
    'TechnologyIcon renders known SVG, neutral unknown icon, and missing-asset fallback without duplicates',
    (tester) async {
      final python = resolveTechnology('Python');
      final custom = resolveTechnology('Custom Internal Framework');

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Column(
              children: [
                TechnologyIcon(technology: python, decorative: false),
                TechnologyChip(technology: python),
                TechnologyChip(technology: custom),
                TechnologyIcon(
                  technology: python,
                  bundle: _MissingAssetBundle(),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SvgPicture), findsNWidgets(3));
      expect(find.byIcon(AppIcons.code), findsNWidgets(2));
      // 1 from standalone decorative:false icon + 1 from chip Text (0 duplicate from chip's SVG icon).
      expect(find.bySemanticsLabel('Python'), findsNWidgets(2));
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('Custom Internal Framework'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ProjectListScreen caps long stacks with +N while ProjectDetailScreen exposes every technology',
    (tester) async {
      var getCount = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/projects/') {
            getCount += 1;
            return http.Response(
              jsonEncode([
                {
                  'id': 'multi-1',
                  'title': 'Multi Stack Showcase',
                  'description': 'Combines systems and web runtimes.',
                  'tech_stack':
                      'Python, JS, Rust, Java, Custom Internal Framework',
                  'project_url': '',
                },
              ]),
              200,
            );
          }
          return http.Response('[]', 200);
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(FloatingNavDock),
          matching: find.text('Projects'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProjectListScreen), findsOneWidget);
      expect(getCount, 1);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('JavaScript'), findsOneWidget);
      expect(find.text('Rust'), findsOneWidget);
      expect(find.text('Java'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('1 more technology')),
        findsOneWidget,
      );
      expect(find.text('Custom Internal Framework'), findsNothing);
      expect(find.byType(SvgPicture), findsNWidgets(4));

      await tester.tap(find.text('Multi Stack Showcase'));
      await tester.pumpAndSettle();

      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('JavaScript'), findsOneWidget);
      expect(find.text('Rust'), findsOneWidget);
      expect(find.text('Java'), findsOneWidget);
      expect(find.text('Custom Internal Framework'), findsOneWidget);
      expect(find.text('+1'), findsNothing);
      expect(find.byType(SvgPicture), findsNWidgets(4));
      expect(find.byIcon(AppIcons.code), findsOneWidget);
      expect(getCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Add Project live preview updates cleanly, preserves raw POST payload, and renders server icons in confirmation dialog',
    (tester) async {
      final serverProjects = <Map<String, dynamic>>[];
      Map<String, dynamic>? postedBody;

      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/auth/token/')) {
            return http.Response('{"token":"tok-v22"}', 200);
          }
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/projects/') {
            return http.Response(jsonEncode(serverProjects), 200);
          }
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/projects/') {
            postedBody = jsonDecode(request.body) as Map<String, dynamic>;
            final created = {'id': 'created-v22', ...postedBody!};
            serverProjects.add(created);
            return http.Response(jsonEncode(created), 201);
          }
          return http.Response('[]', 200);
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();

      final addProjectBtn = find.text('Add Project');
      await tester.ensureVisible(addProjectBtn);
      await tester.pumpAndSettle();
      await tester.tap(addProjectBtn);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'qa');
      await tester.enterText(find.byType(TextFormField).at(1), 'pw');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Detected technologies'), findsNothing);

      final techField = find.byKey(const Key('technologiesField'));
      await tester.enterText(techField, 'Python');
      await tester.pump();
      expect(find.text('Detected technologies'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TechnologyChip),
          matching: find.text('Python'),
        ),
        findsOneWidget,
      );

      await tester.enterText(techField, 'Python, JS');
      await tester.pump();
      expect(find.text('JavaScript'), findsOneWidget);

      await tester.enterText(techField, 'Rust, Java');
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(TechnologyChip),
          matching: find.text('Python'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(TechnologyChip),
          matching: find.text('JavaScript'),
        ),
        findsNothing,
      );
      expect(find.text('Rust'), findsOneWidget);
      expect(find.text('Java'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('projectNameField')),
        'Polyglot Engine',
      );
      await tester.enterText(
        find.byKey(const Key('descriptionField')),
        'Multi-language portfolio entry.',
      );
      const rawStack = 'Python, JS, Rust, Java, Custom Internal Framework';
      await tester.enterText(techField, rawStack);
      await tester.pump();

      final save = find.byKey(const Key('saveButton'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(postedBody?['tech_stack'], rawStack);
      expect(find.byType(PortfolioSuccessDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PortfolioSuccessDialog),
          matching: find.byType(SvgPicture),
        ),
        findsNWidgets(4),
      );
      expect(
        find.descendant(
          of: find.byType(PortfolioSuccessDialog),
          matching: find.text('Custom Internal Framework'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('View Projects'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectListScreen), findsOneWidget);
      expect(find.text('Polyglot Engine'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ProjectSuccessDialog renders wrapped technology chips cleanly at 320px and 200% text scale',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(2.0),
            disableAnimations: true,
          ),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: PortfolioSuccessDialog(
                heading: 'Project added',
                subtitle: 'Your portfolio has been updated.',
                itemTitle: 'Cross Platform Kernel',
                itemSubtitle: 'Compiled across mobile and desktop targets.',
                technologies: resolveTechStack(
                  'Python, JS, Rust, Java, UltraLongUnknownEnterpriseToolkit',
                ),
                primaryActionLabel: 'View Projects',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Project added'), findsOneWidget);
      expect(find.byType(SvgPicture), findsNWidgets(4));
      expect(find.text('UltraLongUnknownEnterpriseToolkit'), findsOneWidget);
      expect(find.text('View Projects'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
