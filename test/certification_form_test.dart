import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/certification_form.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_success_dialog.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:provider/provider.dart';

const _successTitle = 'Certification added';
const _expirationLabel = 'Expiration Date (optional)';

typedef _RecordedCertRequest = ({
  String method,
  String path,
  Map<String, String> headers,
  String body,
});

class _MockBackend {
  final List<_RecordedCertRequest> posts = [];
  final List<_RecordedCertRequest> gets = [];
  final List<Map<String, dynamic>> serverRows = [];
  final List<FutureOr<http.Response> Function(Map<String, dynamic>)>
  postHandlers = [];
  int loginCount = 0;
  int _nextId = 1;

  ApiClient buildClient() {
    return ApiClient(
      client: MockClient((request) async {
        final headers = request.headers.map(
          (k, v) => MapEntry(k.toLowerCase(), v),
        );
        if (request.url.path.endsWith('/auth/token/')) {
          loginCount += 1;
          return http.Response('{"token":"token-$loginCount"}', 200);
        }
        if (request.url.path.endsWith('/auth/logout/')) {
          return http.Response('', 204);
        }
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/certifications/') {
          gets.add((
            method: request.method,
            path: request.url.path,
            headers: headers,
            body: request.body,
          ));
          return http.Response.bytes(utf8.encode(jsonEncode(serverRows)), 200);
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/certifications/') {
          posts.add((
            method: request.method,
            path: request.url.path,
            headers: headers,
            body: request.body,
          ));
          final decoded = jsonDecode(request.body) as Map<String, dynamic>;
          if (postHandlers.isNotEmpty) {
            return await postHandlers.removeAt(0)(decoded);
          }
          final created = <String, dynamic>{
            'id': _nextId++,
            ...decoded,
            'star_count': 0,
            'is_starred': false,
            'starred_by_names': '',
          };
          serverRows.add(created);
          return http.Response.bytes(utf8.encode(jsonEncode(created)), 201);
        }
        return http.Response('[]', 200);
      }),
    );
  }
}

Future<_MockBackend> _pumpApp(
  WidgetTester tester, {
  List<FutureOr<http.Response> Function(Map<String, dynamic>)>? postHandlers,
}) async {
  final backend = _MockBackend();
  if (postHandlers != null) {
    backend.postHandlers.addAll(postHandlers);
  }
  final api = backend.buildClient();
  addTearDown(api.close);
  await tester.pumpWidget(MyApp(apiClient: api));
  await tester.pumpAndSettle();
  return backend;
}

Future<void> _completeLogin(WidgetTester tester) async {
  expect(find.byType(LoginScreen), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).at(0), 'qa-user');
  await tester.enterText(find.byType(TextFormField).at(1), 'qa-password');
  final submit = find.widgetWithText(ElevatedButton, 'Sign in');
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

Future<void> _openForm(WidgetTester tester) async {
  await _tapVisible(
    tester,
    find.descendant(
      of: find.byType(ItemCard),
      matching: find.text('Add Certification'),
    ),
  );
  if (find.byType(LoginScreen).evaluate().isNotEmpty) {
    await _completeLogin(tester);
  }
  expect(find.byType(CertificationFormPage), findsOneWidget);
}

Future<void> _enterText(WidgetTester tester, String label, String value) async {
  final field = find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _fillText(WidgetTester tester) async {
  await _enterText(tester, 'Certification Name', '  Flutter Associate  ');
  await _enterText(tester, 'Issuing Organization', 'Flutter Academy');
  await _enterText(tester, 'Credential ID', 'FL-123');
  await _enterText(
    tester,
    'Credential URL',
    'https://example.com/verify/FL-123',
  );
}

Future<void> _pickDate(WidgetTester tester, String label, DateTime date) async {
  final button = find.ancestor(
    of: find.text(label),
    matching: find.byType(OutlinedButton),
  );
  await _tapVisible(tester, button);
  final dialog = find.byType(DatePickerDialog);
  final localizations = MaterialLocalizations.of(tester.element(dialog));
  await tester.tap(find.byTooltip(localizations.inputDateModeButtonLabel));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(of: dialog, matching: find.byType(TextFormField)),
    localizations.formatCompactDate(date),
  );
  await tester.tap(
    find.descendant(
      of: dialog,
      matching: find.text(localizations.okButtonLabel),
    ),
  );
  await tester.pumpAndSettle();
  expect(dialog, findsNothing);
}

Future<void> _save(WidgetTester tester) async {
  final button = find.byType(FilledButton);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  expect(button.hitTestable(), findsOneWidget);
  expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  await tester.tap(button.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('required empty or whitespace inputs are rejected without POST', (
    tester,
  ) async {
    final backend = await _pumpApp(tester);
    await _openForm(tester);
    await _enterText(tester, 'Certification Name', '   ');
    await _enterText(tester, 'Credential ID', '   ');
    await _save(tester);

    for (final field in [
      'Certification Name',
      'Issuing Organization',
      'Credential ID',
      'Credential URL',
      'Issue Date',
    ]) {
      expect(find.text('$field is required.'), findsOneWidget);
    }
    expect(find.text(_successTitle), findsNothing);
    expect(backend.posts, isEmpty);
  });

  testWidgets('text and URL max lengths are enforced without POST', (
    tester,
  ) async {
    final backend = await _pumpApp(tester);
    await _openForm(tester);
    for (final field in [
      'Certification Name',
      'Issuing Organization',
      'Credential ID',
    ]) {
      await _enterText(tester, field, 'a' * 256);
    }
    await _enterText(
      tester,
      'Credential URL',
      'https://example.com/${'a' * 181}',
    );
    await _save(tester);

    for (final field in [
      'Certification Name',
      'Issuing Organization',
      'Credential ID',
    ]) {
      expect(
        find.text('$field must be at most 255 characters.'),
        findsOneWidget,
      );
    }
    expect(
      find.text('Credential URL must be at most 200 characters.'),
      findsOneWidget,
    );
    expect(find.text(_successTitle), findsNothing);
    expect(backend.posts, isEmpty);
  });

  testWidgets(
    'invalid URL host, unsafe scheme, and internal spaces are rejected without POST',
    (tester) async {
      final backend = await _pumpApp(tester);
      await _openForm(tester);
      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));

      for (final url in [
        'https:///verify',
        'javascript:alert(1)',
        'https://example.com/a b',
      ]) {
        await _enterText(tester, 'Credential URL', url);
        await _save(tester);
        expect(find.text('Enter a valid HTTP or HTTPS URL.'), findsOneWidget);
        expect(find.text(_successTitle), findsNothing);
      }
      expect(backend.posts, isEmpty);
    },
  );

  testWidgets('date ordering re-validates and POST 201 succeeds on same day', (
    tester,
  ) async {
    final backend = await _pumpApp(tester);
    await _openForm(tester);
    await _fillText(tester);
    await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
    await _pickDate(tester, _expirationLabel, DateTime(2026, 11, 19));
    await _save(tester);
    expect(
      find.text('Expiration Date cannot be earlier than Issue Date.'),
      findsOneWidget,
    );
    expect(find.text(_successTitle), findsNothing);
    expect(backend.posts, isEmpty);

    await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 19));
    await _save(tester);
    expect(backend.posts, hasLength(1));
    expect(find.byType(PortfolioSuccessDialog), findsOneWidget);
    expect(find.text(_successTitle), findsOneWidget);
    expect(find.text('19 Nov 2026'), findsNWidgets(2));
  });

  testWidgets(
    'POST 201 sends tokenized JSON without id, shows server response, and resets form',
    (tester) async {
      final backend = await _pumpApp(
        tester,
        postHandlers: [
          (body) => http.Response(
            jsonEncode({
              'id': 88,
              ...body,
              'name': 'Flutter Associate (Server)',
            }),
            201,
          ),
        ],
      );
      await _openForm(tester);
      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
      await _pickDate(tester, _expirationLabel, DateTime(2027, 11, 20));
      await _save(tester);

      expect(backend.posts, hasLength(1));
      final post = backend.posts.single;
      expect(post.method, 'POST');
      expect(post.path, '/api/v1/certifications/');
      expect(post.headers['authorization'], 'Token token-1');
      final decoded = jsonDecode(post.body) as Map<String, dynamic>;
      expect(decoded, isNot(contains('id')));
      expect(decoded, <String, dynamic>{
        'name': 'Flutter Associate',
        'issuing_organization': 'Flutter Academy',
        'issue_date': '2026-11-20',
        'expiration_date': '2027-11-20',
        'credential_id': 'FL-123',
        'credential_url': 'https://example.com/verify/FL-123',
      });

      expect(find.byType(PortfolioSuccessDialog), findsOneWidget);
      expect(find.text(_successTitle), findsOneWidget);
      for (final value in [
        'Flutter Associate (Server)',
        'Flutter Academy',
        'FL-123',
        'https://example.com/verify/FL-123',
        '20 Nov 2026',
        '20 Nov 2027',
      ]) {
        expect(find.text(value), findsOneWidget);
      }

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(PortfolioSuccessDialog), findsNothing);
      expect(find.byType(CertificationFormPage), findsOneWidget);
      expect(find.text('  Flutter Associate  '), findsNothing);
      expect(find.text('Nov 20, 2027'), findsNothing);

      await _save(tester);
      expect(backend.posts, hasLength(1));
      expect(find.text('Certification Name is required.'), findsOneWidget);
    },
  );

  testWidgets('optional expiration date sends null when cleared', (
    tester,
  ) async {
    final backend = await _pumpApp(tester);
    await _openForm(tester);
    await _fillText(tester);
    await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
    await _pickDate(tester, _expirationLabel, DateTime(2027, 11, 20));
    await _tapVisible(tester, find.byTooltip('Clear expiration date'));
    await _save(tester);

    expect(backend.posts, hasLength(1));
    final decoded =
        jsonDecode(backend.posts.single.body) as Map<String, dynamic>;
    expect(decoded['expiration_date'], isNull);
    expect(find.text('No expiration'), findsOneWidget);
  });

  testWidgets('protected navigation and cancelled login guard form access', (
    tester,
  ) async {
    final backend = await _pumpApp(tester);

    await _tapVisible(
      tester,
      find.descendant(
        of: find.byType(ItemCard),
        matching: find.text('Add Certification'),
      ),
    );
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.byType(CertificationFormPage), findsNothing);

    await _tapVisible(tester, find.byTooltip('Open navigation menu'));
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Certification'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.byType(CertificationFormPage), findsNothing);

    await _tapVisible(
      tester,
      find.descendant(
        of: find.byType(ItemCard),
        matching: find.text('Certifications'),
      ),
    );
    expect(find.byType(CertificationListScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Add Certification'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CertificationListScreen), findsOneWidget);
    expect(find.byType(CertificationFormPage), findsNothing);
    expect(backend.posts, isEmpty);
  });

  testWidgets(
    'POST 201 then View Certifications refreshes list from Home and List',
    (tester) async {
      final backend = await _pumpApp(tester);
      await _openForm(tester);
      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
      await _save(tester);

      await tester.tap(find.text('View Certifications'));
      await tester.pumpAndSettle();
      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(find.text('Flutter Associate'), findsOneWidget);
      expect(backend.gets, hasLength(1));

      await tester.tap(find.byTooltip('Add Certification'));
      await tester.pumpAndSettle();
      expect(find.byType(CertificationFormPage), findsOneWidget);
      await _enterText(tester, 'Certification Name', 'Second Cert');
      await _enterText(tester, 'Issuing Organization', 'Second Org');
      await _enterText(tester, 'Credential ID', 'SEC-2');
      await _enterText(
        tester,
        'Credential URL',
        'https://example.com/verify/SEC-2',
      );
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 21));
      await _save(tester);

      await tester.tap(find.text('View Certifications'));
      await tester.pumpAndSettle();
      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(find.text('Flutter Associate'), findsOneWidget);
      expect(find.text('Second Cert'), findsOneWidget);
      expect(backend.gets, hasLength(2));
    },
  );

  testWidgets(
    'POST 401 clears session, prompts re-login, preserves input, and does not auto-replay',
    (tester) async {
      final backend = await _pumpApp(
        tester,
        postHandlers: [(_) => http.Response('{}', 401)],
      );
      await _openForm(tester);
      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
      await _pickDate(tester, _expirationLabel, DateTime(2027, 11, 20));
      await _save(tester);

      expect(backend.posts, hasLength(1));
      expect(find.byType(PortfolioSuccessDialog), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );

      final auth = tester.element(find.byType(LoginScreen)).read<AuthState>();
      expect(auth.isLoggedIn, isFalse);
      expect(auth.token, isNull);

      await _completeLogin(tester);
      expect(find.byType(CertificationFormPage), findsOneWidget);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.token, 'token-2');
      expect(backend.posts, hasLength(1));

      expect(find.text('  Flutter Associate  '), findsOneWidget);
      expect(find.text('Flutter Academy'), findsOneWidget);
      expect(find.text('FL-123'), findsOneWidget);
      expect(find.text('https://example.com/verify/FL-123'), findsOneWidget);
      expect(find.text('Nov 20, 2026'), findsOneWidget);
      expect(find.text('Nov 20, 2027'), findsOneWidget);

      await _save(tester);
      expect(backend.posts, hasLength(2));
      expect(backend.posts[1].headers['authorization'], 'Token token-2');
      expect(find.text(_successTitle), findsOneWidget);
    },
  );

  testWidgets('POST 403 preserves session and input without re-login', (
    tester,
  ) async {
    final backend = await _pumpApp(
      tester,
      postHandlers: [(_) => http.Response('{}', 403)],
    );
    await _openForm(tester);
    await _fillText(tester);
    await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
    await _save(tester);

    expect(backend.posts, hasLength(1));
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(find.byType(CertificationFormPage), findsOneWidget);
    expect(
      find.text('You do not have permission to perform this action.'),
      findsOneWidget,
    );
    expect(find.text('  Flutter Associate  '), findsOneWidget);

    final auth = tester
        .element(find.byType(CertificationFormPage))
        .read<AuthState>();
    expect(auth.isLoggedIn, isTrue);
    expect(auth.token, 'token-1');
  });

  testWidgets('POST 400 and network failure preserve input and show SnackBar', (
    tester,
  ) async {
    final backend = await _pumpApp(
      tester,
      postHandlers: [
        (_) => http.Response('{"name":["Invalid"]}', 400),
        (_) => throw http.ClientException('offline'),
      ],
    );
    await _openForm(tester);
    await _fillText(tester);
    await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
    await _save(tester);

    expect(backend.posts, hasLength(1));
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(
      find.text(
        'The server rejected the submitted data. Please review your input.',
      ),
      findsOneWidget,
    );
    expect(find.text('  Flutter Associate  '), findsOneWidget);

    await _save(tester);
    expect(backend.posts, hasLength(2));
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(find.text('Could not connect to the server.'), findsOneWidget);
    expect(find.text('  Flutter Associate  '), findsOneWidget);
  });

  testWidgets(
    'cancelling re-login after 401 keeps logged out, preserves input, and avoids auto-replay',
    (tester) async {
      final backend = await _pumpApp(
        tester,
        postHandlers: [(_) => http.Response('{}', 401)],
      );
      await _openForm(tester);
      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
      await _pickDate(tester, _expirationLabel, DateTime(2027, 11, 20));
      await _save(tester);

      expect(backend.posts, hasLength(1));
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(CertificationFormPage), findsOneWidget);
      expect(backend.posts, hasLength(1));
      final auth = tester
          .element(find.byType(CertificationFormPage))
          .read<AuthState>();
      expect(auth.isLoggedIn, isFalse);
      expect(auth.token, isNull);
      expect(find.text('  Flutter Associate  '), findsOneWidget);
      expect(find.text('Nov 20, 2027'), findsOneWidget);

      await _save(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      await _completeLogin(tester);
      expect(backend.posts, hasLength(2));
      expect(backend.posts[1].headers['authorization'], 'Token token-2');
      expect(find.text(_successTitle), findsOneWidget);
    },
  );

  testWidgets(
    'Close after 201 from List then Back triggers certification list refresh',
    (tester) async {
      final backend = await _pumpApp(tester);
      await _tapVisible(
        tester,
        find.descendant(
          of: find.byType(ItemCard),
          matching: find.text('Certifications'),
        ),
      );
      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(backend.gets, hasLength(1));

      await tester.tap(find.byTooltip('Add Certification'));
      await tester.pumpAndSettle();
      await _completeLogin(tester);

      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
      await _save(tester);
      expect(find.text(_successTitle), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(CertificationFormPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CertificationListScreen), findsOneWidget);
      expect(backend.gets, hasLength(2));
      expect(find.text('Flutter Associate'), findsOneWidget);
    },
  );

  testWidgets(
    '200% text scale and long Unicode strings render without overflow',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final backend = _MockBackend();
      final api = backend.buildClient();
      addTearDown(api.close);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MyApp(apiClient: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await _openForm(tester);
      await _enterText(
        tester,
        'Certification Name',
        'Security Architecture Şebnem Çağrı Café',
      );
      await _enterText(
        tester,
        'Issuing Organization',
        'İstanbul Teknik Enstitüsü',
      );
      await _enterText(tester, 'Credential ID', 'TR-İĞŞ-2026');
      await _enterText(
        tester,
        'Credential URL',
        'https://example.com/verify/unicode-cert-2026',
      );
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));
      await _save(tester);

      expect(find.text(_successTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'prevents duplicate submission and disables drawer during in-flight POST',
    (tester) async {
      final pendingPost = Completer<http.Response>();
      final backend = await _pumpApp(
        tester,
        postHandlers: [(_) => pendingPost.future],
      );
      await _openForm(tester);
      await _fillText(tester);
      await _pickDate(tester, 'Issue Date', DateTime(2026, 11, 20));

      final button = find.byType(FilledButton);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button.hitTestable());
      await tester.pump();

      expect(find.text('Saving...'), findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).last).drawer,
        isNull,
      );
      await tester.tap(button.hitTestable());
      await tester.pump();
      expect(backend.posts, hasLength(1));

      pendingPost.complete(
        http.Response(
          jsonEncode({
            'id': 55,
            'name': 'Flutter Associate',
            'issuing_organization': 'Flutter Academy',
            'issue_date': '2026-11-20',
            'expiration_date': null,
            'credential_id': 'FL-123',
            'credential_url': 'https://example.com/verify/FL-123',
          }),
          201,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_successTitle), findsOneWidget);
    },
  );

  for (final size in const [
    Size(320, 640),
    Size(390, 844),
    Size(768, 1024),
    Size(1280, 800),
  ]) {
    testWidgets(
      'Save remains reachable at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final backend = await _pumpApp(tester);
        await _openForm(tester);

        if (size.width == 320) {
          await _enterText(tester, 'Certification Name', 'Flutter Associate');
          tester.view.viewInsets = const FakeViewPadding(bottom: 280);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpAndSettle();

          final saveButton = find.text('Save').hitTestable();
          await tester.dragUntilVisible(
            saveButton,
            find.byType(SingleChildScrollView),
            const Offset(0, -180),
          );
          await tester.tap(saveButton);
          await tester.pumpAndSettle();
        } else {
          await _save(tester);
        }
        expect(find.text('Issue Date is required.'), findsOneWidget);
        expect(backend.posts, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
