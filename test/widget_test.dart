import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/certification_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/theme/app_tokens.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_success_dialog.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:provider/provider.dart';

typedef _ProjectPost = ({
  String method,
  String path,
  Map<String, dynamic> body,
  String? authorization,
  int status,
});

Future<List<_ProjectPost>> _pumpApp(
  WidgetTester tester, {
  int createStatus = 201,
  String? returnedTitle,
}) async {
  final posts = <_ProjectPost>[];
  final api = ApiClient(
    client: MockClient((request) async {
      if (request.url.path.endsWith('/auth/token/')) {
        return http.Response('{"token":"test-token"}', 200);
      }
      if (request.url.path.endsWith('/auth/logout/')) {
        return http.Response('', 204);
      }
      if (request.method == 'GET') return http.Response('[]', 200);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      posts.add((
        method: request.method,
        path: request.url.path,
        body: body,
        authorization: request.headers['authorization'],
        status: createStatus,
      ));
      if (createStatus != 201) return http.Response('{}', createStatus);
      return http.Response(
        jsonEncode({
          'id': '30fd83fd-4be5-4492-a4ef-fe2dc096ceaa',
          ...body,
          'title': ?returnedTitle,
        }),
        createStatus,
      );
    }),
  );
  addTearDown(api.close);
  await tester.pumpWidget(MyApp(apiClient: api));
  await tester.pumpAndSettle();
  return posts;
}

void _expectProjectPost(
  _ProjectPost post,
  int status, {
  String name = 'Project Alpha',
  String description = 'Project alpha description',
  String technologies = 'Flutter, Django',
  String link = 'https://example.com/alpha',
}) {
  expect(post.method, 'POST');
  expect(post.path, '/api/v1/projects/');
  expect(post.authorization, 'Token test-token');
  expect(post.status, status);
  expect(post.body, {
    'title': name,
    'description': description,
    'tech_stack': technologies,
    'project_url': link,
    'project_image_url': 'https://example.com/alpha.png',
  });
}

Future<void> _completeLogin(WidgetTester tester) async {
  expect(find.byType(LoginScreen), findsOneWidget);
  await tester.enterText(find.byType(TextFormField).at(0), 'test-user');
  await tester.enterText(find.byType(TextFormField).at(1), 'test-password');
  final submit = find.widgetWithText(ElevatedButton, 'Sign in');
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
}

Future<void> _tapHomeCard(WidgetTester tester, String label) async {
  final card = find.descendant(
    of: find.byType(ItemCard),
    matching: find.text(label),
  );
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card.hitTestable());
  await tester.pumpAndSettle();
}

Future<void> _openFormFromCard(WidgetTester tester) async {
  await _tapHomeCard(tester, 'Add Project');
  if (find.byType(LoginScreen).evaluate().isNotEmpty) {
    await _completeLogin(tester);
  }
}

Future<void> _enterFormValues(
  WidgetTester tester, {
  String name = 'Project Alpha',
  String description = 'Project alpha description',
  String technologies = 'Flutter, Django',
  String link = 'https://example.com/alpha',
  String image = 'https://example.com/alpha.png',
}) async {
  await tester.enterText(find.byKey(const Key('projectNameField')), name);
  await tester.enterText(
    find.byKey(const Key('descriptionField')),
    description,
  );

  await tester.ensureVisible(find.byKey(const Key('technologiesField')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('technologiesField')),
    technologies,
  );

  await tester.ensureVisible(find.byKey(const Key('projectLinkField')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('projectLinkField')), link);
  final imageField = find.byKey(const Key('projectImageField'));
  await tester.ensureVisible(imageField);
  await tester.enterText(imageField, image);
}

Future<void> _tapSave(WidgetTester tester) async {
  final saveButton = find.byKey(const Key('saveButton'));
  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();
  expect(saveButton.hitTestable(), findsOneWidget);
  expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);
  await tester.tap(saveButton.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('MyApp displays MyPortfolio brand header without DEBUG banner', (
    tester,
  ) async {
    await _pumpApp(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.locale, const Locale('en', 'US'));
    expect(find.text('MyPortfolio'), findsOneWidget);
  });

  testWidgets('personal identity InfoCards display accurately', (tester) async {
    await _pumpApp(tester);

    expect(find.text('NPM'), findsOneWidget);
    expect(find.text('2506614712'), findsOneWidget);
    expect(find.text('Name'), findsNothing);
    expect(find.text('Glenn Josia Devano'), findsOneWidget);
    expect(find.text('Information Systems'), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(find.text('Class'), findsOneWidget);
    expect(find.text('PBP F'), findsOneWidget);
    expect(find.text('Burhan'), findsNothing);
    expect(find.text('2406000001'), findsNothing);
    expect(find.text('PBP A'), findsNothing);
  });

  testWidgets('MyHomePage remains a StatelessWidget', (tester) async {
    await _pumpApp(tester);

    final homePage = tester.widget<MyHomePage>(find.byType(MyHomePage));
    expect(homePage, isA<StatelessWidget>());
  });

  testWidgets(
    'homepage renders asymmetric portfolio and management actions with Lucide icons',
    (tester) async {
      await _pumpApp(tester);

      final cards = tester.widgetList<ItemCard>(find.byType(ItemCard)).toList();
      expect(cards, hasLength(4));
      expect(cards.map((c) => c.item.name).toList(), const [
        'Projects',
        'Certifications',
        'Add Project',
        'Add Certification',
      ]);
      expect(cards.map((c) => c.item.variant).toList(), const [
        ItemCardVariant.featured,
        ItemCardVariant.companion,
        ItemCardVariant.compact,
        ItemCardVariant.compact,
      ]);
      expect(find.byIcon(AppIcons.projects), findsWidgets);
      expect(find.byIcon(AppIcons.certifications), findsWidgets);
      expect(find.byIcon(AppIcons.addProject), findsOneWidget);
      expect(find.byIcon(AppIcons.addCertification), findsOneWidget);
      expect(find.byIcon(AppIcons.signIn), findsWidgets);
      expect(find.text('Sign in'), findsOneWidget);
    },
  );

  testWidgets(
    'dark Navy-Teal theme, drawer active state, and 200% scale hold at 320px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final api = ApiClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MyApp(apiClient: api),
        ),
      );
      await tester.pumpAndSettle();

      final theme = Theme.of(tester.element(find.byType(MyHomePage)));
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.paper);
      expect(theme.colorScheme.primary, AppColors.accent);
      expect(theme.colorScheme.surface, AppColors.surface);
      expect(tester.takeException(), isNull);

      await _openDrawer(tester);
      final homeTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.descendant(
            of: find.byType(LeftDrawer),
            matching: find.text('Home'),
          ),
          matching: find.byType(ListTile),
        ),
      );
      expect(homeTile.selected, isTrue);
      expect(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text('Guest'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LoginScreen supports password visibility toggle and 200% scale at 320px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final api = ApiClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(api.close);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MyApp(apiClient: api),
        ),
      );
      await tester.pumpAndSettle();

      await _openDrawer(tester);
      final drawerList = find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.byType(ListView),
      );
      final loginTile = find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Sign in'),
      );
      await tester.dragUntilVisible(
        loginTile,
        drawerList,
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      await tester.tap(loginTile.hitTestable());
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      Finder passwordEditable() => find.descendant(
        of: find.byType(TextFormField).at(1),
        matching: find.byType(EditableText),
      );
      expect(
        tester.widget<EditableText>(passwordEditable()).obscureText,
        isTrue,
      );

      final showToggle = find.byTooltip('Show password');
      await tester.ensureVisible(showToggle);
      await tester.pumpAndSettle();
      await tester.tap(showToggle.hitTestable());
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(passwordEditable()).obscureText,
        isFalse,
      );

      final hideToggle = find.byTooltip('Hide password');
      await tester.tap(hideToggle.hitTestable());
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(passwordEditable()).obscureText,
        isTrue,
      );
    },
  );

  testWidgets(
    'accessibility: 48dp touch targets and state-aware floatingLabelStyle',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final api = ApiClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(api.close);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MyApp(apiClient: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final theme = Theme.of(tester.element(find.byType(MyHomePage)));
      expect(theme.visualDensity, VisualDensity.standard);
      final textBtnMin = theme.textButtonTheme.style?.minimumSize?.resolve({});
      expect(textBtnMin?.height, greaterThanOrEqualTo(48));

      final floating =
          theme.inputDecorationTheme.floatingLabelStyle!
              as WidgetStateTextStyle;
      expect(floating.resolve({WidgetState.error}).color, AppColors.errorText);
      expect(floating.resolve({WidgetState.focused}).color, AppColors.accent);
      expect(floating.resolve({}).color, AppColors.muted);

      await _openDrawer(tester);
      final drawerList = find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.byType(ListView),
      );
      for (final title in ['Home', 'Projects', 'Certifications']) {
        final tile = find.ancestor(
          of: find.descendant(
            of: find.byType(LeftDrawer),
            matching: find.text(title),
          ),
          matching: find.byType(ListTile),
        );
        await tester.dragUntilVisible(tile, drawerList, const Offset(0, -80));
        await tester.pumpAndSettle();
        final tileBox = tester.renderObject<RenderBox>(tile);
        expect(tileBox.size.height, greaterThanOrEqualTo(48));
      }

      final loginTile = find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Sign in'),
      );
      await tester.dragUntilVisible(
        loginTile,
        drawerList,
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      await tester.tap(loginTile.hitTestable());
      await tester.pumpAndSettle();

      final signInBox = tester.renderObject<RenderBox>(
        find.widgetWithText(ElevatedButton, 'Sign in'),
      );
      expect(signInBox.size.height, greaterThanOrEqualTo(48));
    },
  );

  testWidgets('Projects card opens public ProjectListScreen', (tester) async {
    await _pumpApp(tester);

    await _tapHomeCard(tester, 'Projects');
    expect(find.byType(ProjectListScreen), findsOneWidget);
    expect(find.text('No projects yet'), findsOneWidget);
  });

  testWidgets('Add Project prompts login before opening form', (tester) async {
    await _pumpApp(tester);

    await _tapHomeCard(tester, 'Add Project');
    expect(find.byType(ProjectFormPage), findsNothing);
    await _completeLogin(tester);

    expect(find.byType(ProjectFormPage), findsOneWidget);
  });

  testWidgets('Sign out when guest displays English SnackBar', (tester) async {
    await _pumpApp(tester);

    final homeContext = tester.element(find.byType(MyHomePage));
    await signOut(homeContext);
    await tester.pump();

    expect(find.text('You are not signed in.'), findsOneWidget);
  });

  testWidgets('drawer displays English navigation groups and sign-in action', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openDrawer(tester);

    expect(find.byType(LeftDrawer), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('MyPortfolio'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Portfolio'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Manage'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Account'),
      ),
      findsOneWidget,
    );
    for (final label in [
      'Home',
      'Projects',
      'Certifications',
      'Add Project',
      'Add Certification',
      'Sign in',
    ]) {
      expect(
        find.descendant(
          of: find.byType(LeftDrawer),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('drawer Add Project opens ProjectFormPage', (tester) async {
    await _pumpApp(tester);
    await _openDrawer(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Project'),
      ),
    );
    await tester.pumpAndSettle();
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await _completeLogin(tester);
    }

    expect(find.byType(ProjectFormPage), findsOneWidget);
    expect(find.text('Add Project'), findsOneWidget);
  });

  testWidgets('drawer Home from form returns to MyHomePage', (tester) async {
    await _pumpApp(tester);
    await _openDrawer(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Project'),
      ),
    );
    await tester.pumpAndSettle();
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await _completeLogin(tester);
    }

    await _openDrawer(tester);
    await tester.tap(
      find.descendant(of: find.byType(LeftDrawer), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.text('Glenn Josia Devano'), findsOneWidget);
  });

  testWidgets('back from form returns to home', (tester) async {
    await _pumpApp(tester);
    await _openFormFromCard(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('Add Certification card opens form and Back returns to Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpApp(tester);
    await _tapHomeCard(tester, 'Add Certification');
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await _completeLogin(tester);
    }

    expect(find.byType(CertificationFormPage), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.text('Certification Name'), findsOneWidget);
    expect(find.text('Issuing Organization'), findsOneWidget);
    expect(find.text('Credential ID'), findsOneWidget);
    expect(find.text('Credential URL'), findsOneWidget);
    expect(find.text('Issue Date'), findsOneWidget);
    expect(find.text('Expiration Date (optional)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('drawer Add Certification returns cleanly to Home', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openDrawer(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Certification'),
      ),
    );
    await tester.pumpAndSettle();
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await _completeLogin(tester);
    }

    expect(find.byType(CertificationFormPage), findsOneWidget);
    await _openDrawer(tester);
    expect(find.byType(LeftDrawer), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(LeftDrawer), matching: find.text('Home')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MyHomePage, skipOffstage: false), findsOneWidget);
    expect(
      find.byType(CertificationFormPage, skipOffstage: false),
      findsNothing,
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('switching between forms via drawer does not stack routes', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openFormFromCard(tester);

    await _openDrawer(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Certification'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CertificationFormPage), findsOneWidget);
    expect(find.byType(ProjectFormPage, skipOffstage: false), findsNothing);

    await _openDrawer(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Project'),
      ),
    );
    await tester.pumpAndSettle();
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await _completeLogin(tester);
    }
    expect(find.byType(ProjectFormPage), findsOneWidget);
    expect(
      find.byType(CertificationFormPage, skipOffstage: false),
      findsNothing,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('selecting active Certification form preserves entered input', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _tapHomeCard(tester, 'Add Certification');
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await _completeLogin(tester);
    }
    await tester.enterText(find.byType(TextFormField).first, 'Certification A');

    await _openDrawer(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Add Certification'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CertificationFormPage), findsOneWidget);
    expect(find.text('Certification A'), findsOneWidget);
  });

  testWidgets('five project serializer fields appear', (tester) async {
    await _pumpApp(tester);
    await _openFormFromCard(tester);

    expect(find.byKey(const Key('projectNameField')), findsOneWidget);
    expect(find.byKey(const Key('descriptionField')), findsOneWidget);
    expect(find.byKey(const Key('projectImageField')), findsOneWidget);
    expect(find.byKey(const Key('technologiesField')), findsOneWidget);
    expect(find.byKey(const Key('projectLinkField')), findsOneWidget);
    expect(find.byKey(const Key('saveButton')), findsOneWidget);
  });

  testWidgets('empty project form is rejected without POST', (tester) async {
    final posts = await _pumpApp(tester);
    await _openFormFromCard(tester);

    await _tapSave(tester);

    expect(find.text('Project Title is required.'), findsOneWidget);
    expect(find.text('Description is required.'), findsOneWidget);
    expect(find.text('Tech Stack is required.'), findsOneWidget);
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(posts, isEmpty);
  });

  testWidgets('whitespace-only project input is rejected', (tester) async {
    final posts = await _pumpApp(tester);
    await _openFormFromCard(tester);

    await tester.enterText(find.byKey(const Key('projectNameField')), '   ');
    await tester.enterText(find.byKey(const Key('descriptionField')), '   ');
    await _tapSave(tester);

    expect(find.text('Project Title is required.'), findsOneWidget);
    expect(find.text('Description is required.'), findsOneWidget);
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(posts, isEmpty);
  });

  testWidgets('invalid image URL is rejected before POST', (tester) async {
    final posts = await _pumpApp(tester);
    await _openFormFromCard(tester);
    await _enterFormValues(tester, image: 'javascript:alert(1)');
    await _tapSave(tester);
    expect(find.text('Enter a valid HTTP or HTTPS URL.'), findsOneWidget);
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(posts, isEmpty);
  });

  testWidgets('cancelling login blocks protected navigation', (tester) async {
    await _pumpApp(tester);
    await _tapHomeCard(tester, 'Add Project');
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.byType(ProjectFormPage), findsNothing);
  });

  for (final status in [401, 403]) {
    testWidgets('POST $status preserves input without success dialog', (
      tester,
    ) async {
      final posts = await _pumpApp(tester, createStatus: status);
      await _openFormFromCard(tester);
      await _enterFormValues(tester);
      await _tapSave(tester);
      _expectProjectPost(posts.single, status);
      expect(find.byType(PortfolioSuccessDialog), findsNothing);
      expect(find.text('Project Alpha'), findsOneWidget);
      expect(
        find.text(
          status == 401
              ? 'Your session has expired. Please sign in again.'
              : 'You do not have permission to perform this action.',
        ),
        findsOneWidget,
      );
      final auth = tester
          .element(find.byType(ProjectFormPage))
          .read<AuthState>();
      expect(auth.isLoggedIn, status == 403);
    });
  }

  testWidgets('Sign out calls logout endpoint and updates drawer menu', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openFormFromCard(tester);
    await _openDrawer(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Sign out'),
      ),
    );
    await tester.pumpAndSettle();
    await _openDrawer(tester);
    expect(
      find.descendant(
        of: find.byType(LeftDrawer),
        matching: find.text('Sign in'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('valid project form displays five server values in dialog', (
    tester,
  ) async {
    final posts = await _pumpApp(tester, returnedTitle: 'Project Alpha API');
    await _openFormFromCard(tester);
    await _enterFormValues(tester);
    await _tapSave(tester);

    _expectProjectPost(posts.single, 201);
    expect(find.byType(PortfolioSuccessDialog), findsOneWidget);
    expect(find.text('Project added'), findsOneWidget);
    expect(find.text('Project Alpha API'), findsOneWidget);
    expect(find.text('Project alpha description'), findsOneWidget);
    expect(find.text('https://example.com/alpha.png'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Django'), findsOneWidget);
    expect(find.text('https://example.com/alpha'), findsOneWidget);
  });

  testWidgets('Close dismisses dialog and resets all form fields', (
    tester,
  ) async {
    final posts = await _pumpApp(tester);
    await _openFormFromCard(tester);
    await _enterFormValues(tester);
    await _tapSave(tester);
    _expectProjectPost(posts.single, 201);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(find.text('Project Alpha'), findsNothing);
    expect(find.text('Project alpha description'), findsNothing);
    expect(find.text('Flutter, Django'), findsNothing);
    expect(find.text('https://example.com/alpha'), findsNothing);
  });

  testWidgets('submit after reset does not reuse stale values', (tester) async {
    final posts = await _pumpApp(tester);
    await _openFormFromCard(tester);
    await _enterFormValues(tester);
    await _tapSave(tester);
    _expectProjectPost(posts.single, 201);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await _tapSave(tester);
    expect(find.byType(PortfolioSuccessDialog), findsNothing);
    expect(find.text('Project Title is required.'), findsOneWidget);
    expect(posts, hasLength(1));

    await _enterFormValues(
      tester,
      name: 'Project Beta',
      description: 'Beta description',
      technologies: 'Flutter',
      link: 'https://example.com/beta',
    );
    await _tapSave(tester);

    expect(posts, hasLength(2));
    _expectProjectPost(
      posts.last,
      201,
      name: 'Project Beta',
      description: 'Beta description',
      technologies: 'Flutter',
      link: 'https://example.com/beta',
    );
    expect(find.text('Project Beta'), findsOneWidget);
    expect(find.text('Beta description'), findsOneWidget);
    expect(find.text('Project Alpha'), findsNothing);
  });

  for (final size in const [
    Size(320, 640),
    Size(360, 800),
    Size(390, 844),
    Size(430, 932),
    Size(768, 1024),
    Size(1280, 800),
    Size(1440, 900),
  ]) {
    testWidgets(
      'home and project Save remain usable at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final posts = await _pumpApp(tester);
        expect(find.text('Glenn Josia Devano'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _openFormFromCard(tester);
        expect(find.byType(ProjectFormPage), findsOneWidget);
        await _tapSave(tester);
        expect(find.text('Project Title is required.'), findsOneWidget);
        expect(posts, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
