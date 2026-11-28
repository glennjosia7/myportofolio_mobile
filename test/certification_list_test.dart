import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/certification_detail_screen.dart';
import 'package:myportofolio_mobile/screens/certification_form.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';

Future<void> _tapHomeCard(WidgetTester tester, String label) async {
  final card = find.descendant(
    of: find.byType(ItemCard),
    matching: find.text(label),
  );
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card.hitTestable());
}

void main() {
  testWidgets(
    'public GET once, loading, retry, empty refresh, and certification details',
    (tester) async {
      final initialResponse = Completer<http.Response>();
      final requests =
          <({String method, String path, Map<String, String> headers})>[];
      final api = ApiClient(
        client: MockClient((request) async {
          requests.add((
            method: request.method,
            path: request.url.path,
            headers: request.headers.map(
              (k, v) => MapEntry(k.toLowerCase(), v),
            ),
          ));
          switch (requests.length) {
            case 1:
              return initialResponse.future;
            case 2:
              return http.Response('[]', 200);
            default:
              return http.Response(
                jsonEncode([
                  {
                    'id': 1,
                    'name': 'Cloud Architect',
                    'issuing_organization': 'Cloud Org',
                    'issue_date': '2026-01-15',
                    'expiration_date': '2029-01-15',
                    'credential_id': 'CERT-101',
                    'credential_url': 'https://example.com/verify/CERT-101',
                  },
                  {
                    'id': 2,
                    'name': 'Lifetime Security',
                    'issuing_organization': 'Sec Guild',
                    'issue_date': '2026-03-20',
                    'expiration_date': null,
                    'credential_id': 'CERT-202',
                    'credential_url': 'https://example.com/verify/CERT-202',
                  },
                ]),
                200,
              );
          }
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();
      await _tapHomeCard(tester, 'Certifications');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading certifications...'), findsOneWidget);
      expect(requests, hasLength(1));

      initialResponse.complete(http.Response('{}', 503));
      await tester.pumpAndSettle();
      expect(find.text('Unable to load certifications'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('No certifications yet'), findsOneWidget);
      expect(requests, hasLength(2));

      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(requests, hasLength(3));
      expect(find.text('Cloud Architect'), findsOneWidget);
      expect(find.text('Lifetime Security'), findsOneWidget);

      await tester.tap(find.text('Cloud Architect'));
      await tester.pumpAndSettle();
      expect(find.byType(CertificationDetailScreen), findsOneWidget);
      expect(find.text('Cloud Org'), findsWidgets);
      expect(find.text('CERT-101'), findsOneWidget);
      expect(find.text('15 Jan 2026'), findsOneWidget);
      expect(find.text('15 Jan 2029'), findsOneWidget);
      expect(find.text('https://example.com/verify/CERT-101'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(requests, hasLength(3));

      await tester.tap(find.text('Lifetime Security'));
      await tester.pumpAndSettle();
      expect(find.text('No expiration'), findsWidgets);

      for (final request in requests) {
        expect(request.method, 'GET');
        expect(request.path, '/api/v1/certifications/');
        expect(request.headers, isNot(contains('authorization')));
      }
    },
  );

  testWidgets(
    'drawer Certifications opens list and avoids redundant reload when active',
    (tester) async {
      final requests = <String>[];
      final api = ApiClient(
        client: MockClient((request) async {
          requests.add('${request.method} ${request.url.path}');
          return http.Response('[]', 200);
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text('Certifications'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(requests, ['GET /api/v1/certifications/']);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text('Certifications'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(requests, ['GET /api/v1/certifications/']);
    },
  );

  testWidgets('certification list and detail with long text/URL hold at 320x640', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const longName =
        'Distributed Systems Security and Enterprise Cloud Architecture Specialist';
    const longUrl =
        'https://verify.example.com/certificates/organization/department/2026/very-long-credential-identifier-001';
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode([
            {
              'id': 11,
              'name': longName,
              'issuing_organization': 'National Certification Institute',
              'issue_date': '2026-10-01',
              'expiration_date': null,
              'credential_id': 'LONG-CRED-2026-001',
              'credential_url': longUrl,
            },
          ]),
          200,
        ),
      ),
    );
    addTearDown(api.close);

    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.pumpAndSettle();

    await _tapHomeCard(tester, 'Certifications');
    await tester.pumpAndSettle();

    expect(find.byType(CertificationListScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(longName));
    await tester.pumpAndSettle();

    expect(find.byType(CertificationDetailScreen), findsOneWidget);
    expect(find.text(longUrl), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'pull-to-refresh failure then Retry recovers without duplicate GET on rebuild',
    (tester) async {
      final requests = <String>[];
      final api = ApiClient(
        client: MockClient((request) async {
          requests.add('${request.method} ${request.url.path}');
          if (requests.length == 2) {
            return http.Response('{}', 503);
          }
          return http.Response(
            jsonEncode([
              {
                'id': 20,
                'name': 'Recovered Cert',
                'issuing_organization': 'International Information Technology Certification Authority Extended Name',
                'issue_date': '2026-11-20',
                'expiration_date': '2028-11-20',
                'credential_id': 'REC-20',
                'credential_url': 'https://example.com/verify/REC-20',
              },
            ]),
            200,
          );
        }),
      );
      addTearDown(api.close);

      late VoidCallback rebuildHost;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setHostState) {
            rebuildHost = () => setHostState(() {});
            return MyApp(apiClient: api);
          },
        ),
      );
      await tester.pumpAndSettle();
      await _tapHomeCard(tester, 'Certifications');
      await tester.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(find.text('Recovered Cert'), findsOneWidget);
      expect(
        find.text('Issued 20 Nov 2026, expires 20 Nov 2028'),
        findsOneWidget,
      );

      rebuildHost();
      await tester.pumpAndSettle();
      expect(requests, hasLength(1));

      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(requests, hasLength(3));
      expect(find.text('Recovered Cert'), findsOneWidget);
      expect(
        find.text('Issued 20 Nov 2026, expires 20 Nov 2028'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Refresh'));
      await tester.pumpAndSettle();
      expect(requests, hasLength(4));
    },
  );

  testWidgets(
    'LeftDrawer rapid taps and switching to Certifications from form keep stack clean',
    (tester) async {
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/auth/token/')) {
            return http.Response('{"token":"drawer-tok"}', 200);
          }
          return http.Response('[]', 200);
        }),
      );
      addTearDown(api.close);

      await tester.pumpWidget(MyApp(apiClient: api));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      final drawerHome = find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Home'),
      );
      await tester.tap(drawerHome);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(drawerHome);
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);

      await _tapHomeCard(tester, 'Certifications');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add Certification'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'qa-user');
      await tester.enterText(find.byType(TextFormField).at(1), 'qa-pass');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.byType(CertificationFormPage), findsOneWidget);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text('Certifications'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CertificationListScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);
    },
  );
}
