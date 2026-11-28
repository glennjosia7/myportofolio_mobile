import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/theme/app_theme.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/widgets/floating_nav_dock.dart';
import 'package:myportofolio_mobile/widgets/glass_surface.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_success_dialog.dart';

void main() {
  test('formatters parse dates, tech tags, and monograms safely', () {
    expect(formatDisplayDate('2026-11-28'), '28 Nov 2026');
    expect(formatDisplayDate('2026-01-05'), '5 Jan 2026');
    expect(formatDisplayDate('invalid-date'), 'invalid-date');

    expect(parseTechTags('Python'), ['Python']);
    expect(parseTechTags('Flutter, Dart; Django | REST'), [
      'Flutter',
      'Dart',
      'Django',
      'REST',
    ]);
    expect(parseTechTags('   '), isEmpty);

    expect(projectMonogram('FlagWarden'), 'FW');
    expect(projectMonogram('Portfolio Mobile'), 'PM');
    expect(projectMonogram('Atlas'), 'AT');
    expect(projectMonogram('  '), 'PR');
  });

  test('resolveApiBaseUrl prioritizes explicit override and safe Web debug default', () {
    expect(
      resolveApiBaseUrl(
        configured: 'https://portfolio.example.com',
        isWeb: true,
        isRelease: true,
      ),
      'https://portfolio.example.com',
    );
    expect(
      resolveApiBaseUrl(
        configured: '  http://127.0.0.1:8000  ',
        isWeb: false,
        isRelease: false,
      ),
      'http://127.0.0.1:8000',
    );
    expect(
      resolveApiBaseUrl(configured: '', isWeb: true, isRelease: false),
      'http://127.0.0.1:8000',
    );
    expect(
      resolveApiBaseUrl(configured: '   ', isWeb: true, isRelease: true),
      isNot('http://127.0.0.1:8000'),
    );
    expect(
      resolveApiBaseUrl(configured: '', isWeb: false, isRelease: false),
      'http://10.0.2.2:8000',
    );
  });

  test(
    'ApiClient maps timeout, network, and HTTP errors to concise English',
    () async {
      final api = ApiClient(
        baseUrl: 'http://127.0.0.1:8000',
        client: MockClient((request) async {
          if (request.url.path.endsWith('/auth/token/')) {
            return http.Response('{}', 400);
          }
          throw TimeoutException('slow');
        }),
      );
      addTearDown(api.close);

      await expectLater(
        api.getProjects(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'The server took too long to respond. Please try again.',
          ),
        ),
      );
      await expectLater(
        api.obtainToken('bad', 'creds'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Invalid username or password.',
          ),
        ),
      );
    },
  );

  testWidgets(
    'FloatingNavDock navigates cleanly without stacking duplicate routes',
    (tester) async {
      final requests = <String>[];
      final api = ApiClient(
        client: MockClient((request) async {
          requests.add('${request.method} ${request.url.path}');
          if (request.url.path.endsWith('/auth/token/')) {
            return http.Response('{"token":"nav-tok"}', 200);
          }
          return http.Response('[]', 200);
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingNavDock), findsOneWidget);
      expect(
        tester.widget<FloatingNavDock>(find.byType(FloatingNavDock)).current,
        NavTab.home,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(FloatingNavDock),
          matching: find.text('Projects'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProjectListScreen), findsOneWidget);
      expect(requests, ['GET /api/v1/projects/']);

      await tester.tap(
        find.descendant(
          of: find.byType(FloatingNavDock),
          matching: find.text('Projects'),
        ),
      );
      await tester.pumpAndSettle();
      expect(requests, ['GET /api/v1/projects/']);

      await tester.tap(
        find.descendant(
          of: find.byType(FloatingNavDock),
          matching: find.text('Certifications'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(requests, [
        'GET /api/v1/projects/',
        'GET /api/v1/certifications/',
      ]);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text('Add Project'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FloatingNavDock), findsNothing);
      await tester.enterText(find.byType(TextFormField).at(0), 'qa');
      await tester.enterText(find.byType(TextFormField).at(1), 'pw');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectFormPage), findsOneWidget);
      expect(find.byType(FloatingNavDock), findsNothing);
    },
  );

  testWidgets(
    'FloatingNavDock hides on keyboard, keeps 48dp InkWells, and stays within blur budget',
    (tester) async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();

      expect(find.byType(BackdropFilter), findsOneWidget);

      final dockInkWell = find.descendant(
        of: find.byType(FloatingNavDock),
        matching: find.byType(InkWell),
      );
      expect(
        tester.renderObject<RenderBox>(dockInkWell.first).size.height,
        greaterThanOrEqualTo(48),
      );

      final menuInkWell = find.descendant(
        of: find.byTooltip('Open navigation menu'),
        matching: find.byType(InkWell),
      );
      final menuSize = tester.renderObject<RenderBox>(menuInkWell).size;
      expect(menuSize.width, greaterThanOrEqualTo(48));
      expect(menuSize.height, greaterThanOrEqualTo(48));

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(
        find.byType(BackdropFilter).evaluate().length,
        lessThanOrEqualTo(2),
      );
      expect(
        find.descendant(
          of: find.descendant(
            of: find.byType(LeftDrawer),
            matching: find.byType(GlassSurface),
          ),
          matching: find.byType(Material),
        ),
        findsWidgets,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text('Projects'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsOneWidget);

      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(FloatingNavDock),
          matching: find.byType(GlassSurface),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'GlassSurface uses solid fallback under highContrast and PressScale honors disableAnimations',
    (tester) async {
      Duration? resolvedReduced;
      Duration? resolvedNormal;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            highContrast: true,
            disableAnimations: true,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                resolvedReduced = AppMotion.resolve(
                  context,
                  AppMotion.component,
                );
                return const PressScale(
                  child: GlassSurface(child: Text('Fallback')),
                );
              },
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      expect(resolvedReduced, Duration.zero);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Fallback')),
      );
      await tester.pump();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1.0,
      );
      await gesture.up();

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            highContrast: false,
            disableAnimations: false,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                resolvedNormal = AppMotion.resolve(
                  context,
                  AppMotion.component,
                );
                return const GlassSurface(child: Text('Glass'));
              },
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(resolvedNormal, AppMotion.component);
    },
  );

  testWidgets(
    'Project success View Projects refreshes list without stacking duplicate routes',
    (tester) async {
      final serverProjects = <Map<String, dynamic>>[];
      var getCount = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/auth/token/')) {
            return http.Response('{"token":"proj-tok"}', 200);
          }
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/projects/') {
            getCount += 1;
            return http.Response(jsonEncode(serverProjects), 200);
          }
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/projects/') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            final created = {
              'id': 'ef79ec6e-42fe-4582-82be-0f164719e35f',
              ...body,
            };
            serverProjects.add(created);
            return http.Response(jsonEncode(created), 201);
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
      expect(getCount, 1);

      await tester.tap(find.byTooltip('Add Project'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'qa');
      await tester.enterText(find.byType(TextFormField).at(1), 'pw');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('projectNameField')),
        'FlagWarden',
      );
      await tester.enterText(
        find.byKey(const Key('descriptionField')),
        'For CTF Gameplay',
      );
      await tester.enterText(
        find.byKey(const Key('technologiesField')),
        'Python',
      );
      final save = find.byKey(const Key('saveButton'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(find.byType(PortfolioSuccessDialog), findsOneWidget);
      expect(find.text('Project added'), findsOneWidget);
      expect(find.text('FlagWarden'), findsOneWidget);
      expect(find.text('For CTF Gameplay'), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('Project URL'), findsNothing);
      expect(find.text('Image URL'), findsNothing);

      await tester.tap(find.text('View Projects'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectListScreen), findsOneWidget);
      expect(find.text('FlagWarden'), findsOneWidget);
      expect(getCount, 2);

      // Back returns straight to Home without duplicate list routes.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);
    },
  );

  testWidgets(
    'PortfolioSuccessDialog scrolls long summaries cleanly at 320x640 and 200% scale',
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
            home: const Scaffold(
              body: PortfolioSuccessDialog(
                heading: 'Certification added',
                subtitle: 'Your portfolio has been updated.',
                itemTitle: 'Enterprise Distributed Cloud Security Architecture Specialist',
                itemSubtitle: 'Universitas Indonesia Cyber Defense Lab',
                accentItemSubtitle: true,
                metadata: [
                  SuccessMetadataRow(
                    label: 'Credential ID',
                    value: 'UI-SEC-2026-VERY-LONG-CREDENTIAL-IDENTIFIER-9999',
                    tabularNumbers: true,
                  ),
                  SuccessMetadataRow(
                    label: 'Issue Date',
                    value: '28 Nov 2026',
                    tabularNumbers: true,
                  ),
                  SuccessMetadataRow(
                    label: 'Expiration Date',
                    value: 'No expiration',
                    tabularNumbers: true,
                  ),
                  SuccessMetadataRow(
                    label: 'Credential URL',
                    value: 'https://verify.example.com/credentials/2026/enterprise-cloud-security-architecture',
                    accentValue: true,
                  ),
                ],
                primaryActionLabel: 'View Certifications',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Certification added'), findsOneWidget);
      expect(find.text('View Certifications'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ProjectDetailScreen renders deliberate cover for sparse FlagWarden and handles invalid images and long tags',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const ProjectDetailScreen(
            project: Project(
              title: 'FlagWarden',
              description: 'For CTF Gameplay',
              techStack: 'Python',
              projectUrl: '',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FlagWarden'), findsOneWidget);
      expect(find.text('FW'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('For CTF Gameplay'), findsOneWidget);
      expect(find.text('Technology'), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('Project link'), findsNothing);
      expect(tester.takeException(), isNull);

      // Invalid image URL + long Unicode title + wrapped multi-tags at 200% text scale.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const ProjectDetailScreen(
              project: Project(
                title: 'Distributed Telemetry Engine Şebnem',
                description: 'Handles streaming metrics across regional nodes.',
                techStack: 'Rust, Go, PostgreSQL, Docker, Kubernetes',
                projectUrl: 'https://example.com/telemetry',
                projectImageUrl: 'javascript:alert(1)',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Invalid image URL.'), findsOneWidget);
      expect(find.text('Rust'), findsOneWidget);
      expect(find.text('Kubernetes'), findsOneWidget);
      expect(find.text('Project link'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
