import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/utils/technology_registry.dart';

void main() {
  group('Technology registry resolution', () {
    test('resolves mandatory aliases and preserves canonical branding', () {
      const expectedCases = <String, (String, String, String)>{
        'Python': ('python', 'Python', 'assets/tech_icons/python.svg'),
        'python': ('python', 'Python', 'assets/tech_icons/python.svg'),
        'PY': ('python', 'Python', 'assets/tech_icons/python.svg'),
        'JS': ('javascript', 'JavaScript', 'assets/tech_icons/javascript.svg'),
        'JavaScript': (
          'javascript',
          'JavaScript',
          'assets/tech_icons/javascript.svg',
        ),
        'Java': ('java', 'Java', 'assets/tech_icons/java.svg'),
        'TS': ('typescript', 'TypeScript', 'assets/tech_icons/typescript.svg'),
        'TypeScript': (
          'typescript',
          'TypeScript',
          'assets/tech_icons/typescript.svg',
        ),
        'Rust': ('rust', 'Rust', 'assets/tech_icons/rust.svg'),
        'Go': ('go', 'Go', 'assets/tech_icons/go.svg'),
        'Golang': ('go', 'Go', 'assets/tech_icons/go.svg'),
        'C': ('c', 'C', 'assets/tech_icons/c.svg'),
        'C++': ('cpp', 'C++', 'assets/tech_icons/cpp.svg'),
        'C#': ('csharp', 'C#', 'assets/tech_icons/csharp.svg'),
        'Dart': ('dart', 'Dart', 'assets/tech_icons/dart.svg'),
        'Flutter': ('flutter', 'Flutter', 'assets/tech_icons/flutter.svg'),
        'Django': ('django', 'Django', 'assets/tech_icons/django.svg'),
        'Django REST Framework': (
          'django_rest_framework',
          'Django REST Framework',
          'assets/tech_icons/django.svg',
        ),
        'Django DRF': (
          'django_rest_framework',
          'Django REST Framework',
          'assets/tech_icons/django.svg',
        ),
        'React': ('react', 'React', 'assets/tech_icons/react.svg'),
        'Node.js': ('nodejs', 'Node.js', 'assets/tech_icons/nodejs.svg'),
        'Next.js': ('nextjs', 'Next.js', 'assets/tech_icons/nextjs.svg'),
        'GitHub Actions': (
          'githubactions',
          'GitHub Actions',
          'assets/tech_icons/githubactions.svg',
        ),
        'GH Actions': (
          'githubactions',
          'GitHub Actions',
          'assets/tech_icons/githubactions.svg',
        ),
        '.NET': ('dotnet', '.NET', 'assets/tech_icons/dotnet.svg'),
        'Postgres': (
          'postgresql',
          'PostgreSQL',
          'assets/tech_icons/postgresql.svg',
        ),
        'Tailwind': (
          'tailwindcss',
          'Tailwind CSS',
          'assets/tech_icons/tailwindcss.svg',
        ),
        'HTML': ('html5', 'HTML5', 'assets/tech_icons/html5.svg'),
        'CSS': ('css3', 'CSS3', 'assets/tech_icons/css3.svg'),
        'Docker': ('docker', 'Docker', 'assets/tech_icons/docker.svg'),
        'Git': ('git', 'Git', 'assets/tech_icons/git.svg'),
        'GitHub': ('github', 'GitHub', 'assets/tech_icons/github.svg'),
      };

      expectedCases.forEach((input, expected) {
        final result = resolveTechnology(input);
        expect(result.isKnown, isTrue, reason: 'Failed for "$input"');
        expect(result.definition!.canonicalId, expected.$1);
        expect(result.displayLabel, expected.$2);
        expect(result.definition!.assetPath, expected.$3);
      });
    });

    test('resolves all remaining Tier B technologies cleanly', () {
      const tierBCases = <String, String>{
        'Vue.js': 'vuejs',
        'Angular': 'angular',
        'Svelte': 'svelte',
        'Bootstrap': 'bootstrap',
        'Flask': 'flask',
        'FastAPI': 'fastapi',
        'Express': 'express',
        'Spring Boot': 'spring',
        'PHP': 'php',
        'Laravel': 'laravel',
        'Ruby': 'ruby',
        'Kotlin': 'kotlin',
        'Swift': 'swift',
        'MySQL': 'mysql',
        'SQLite': 'sqlite',
        'MongoDB': 'mongodb',
        'Redis': 'redis',
        'Linux': 'linux',
        'Bash': 'bash',
        'k8s': 'kubernetes',
      };

      tierBCases.forEach((input, canonicalId) {
        final result = resolveTechnology(input);
        expect(result.isKnown, isTrue, reason: 'Missing "$input"');
        expect(result.definition!.canonicalId, canonicalId);
      });
    });

    test('prevents dangerous substring and sibling false positives', () {
      expect(resolveTechnology('Java').definition!.canonicalId, 'java');
      expect(
        resolveTechnology('JavaScript').definition!.canonicalId,
        'javascript',
      );
      expect(
        resolveTechnology('TypeScript').definition!.canonicalId,
        'typescript',
      );
      expect(resolveTechnology('C++').definition!.canonicalId, 'cpp');
      expect(resolveTechnology('C#').definition!.canonicalId, 'csharp');
      expect(resolveTechnology('C').definition!.canonicalId, 'c');

      const mustStayUnknown = [
        'Custom Internal Framework',
        'React Native',
        'CI/CD',
        'Algorithms',
        'Cargo',
        'GoKart',
        'JavaBeans Runtime',
        'Python Script Helper',
        'Custom Şebnem Engine',
      ];
      for (final raw in mustStayUnknown) {
        final resolved = resolveTechnology(raw);
        expect(resolved.isKnown, isFalse, reason: '"$raw" falsely matched');
        expect(resolved.displayLabel, raw);
      }
    });

    test(
      'normalizes whitespace, handles versions, delimiters, and deduplication',
      () {
        expect(resolveTechnology('  python   ').displayLabel, 'Python');
        expect(
          resolveTechnology('  django   rest   framework ').displayLabel,
          'Django REST Framework',
        );

        final py3 = resolveTechnology('Python 3');
        expect(py3.definition!.canonicalId, 'python');
        expect(py3.displayLabel, 'Python 3');

        final py3Compact = resolveTechnology('python3');
        expect(py3Compact.definition!.canonicalId, 'python');
        expect(py3Compact.displayLabel, 'Python 3');

        final py312 = resolveTechnology('Python 3.12');
        expect(py312.definition!.canonicalId, 'python');
        expect(py312.displayLabel, 'Python 3.12');

        expect(resolveTechnology('Java 21').displayLabel, 'Java 21');
        expect(resolveTechnology('Rust 1.85').displayLabel, 'Rust 1.85');
        expect(resolveTechnology('Flutter 3').displayLabel, 'Flutter 3');
        expect(resolveTechnology('Node.js 22').displayLabel, 'Node.js 22');

        expect(resolveTechStack(''), isEmpty);
        expect(resolveTechStack('   \n  '), isEmpty);
        expect(resolveTechStack(', ; |'), isEmpty);

        expect(resolveTechnology('HTML 5').displayLabel, 'HTML5');
        expect(resolveTechnology('CSS 3').displayLabel, 'CSS3');
        expect(
          resolveTechStack('SQLite3, SQLite 3')
              .map((t) => t.displayLabel)
              .toList(),
          ['SQLite'],
        );
        expect(
          resolveTechnology('.NET').definition!.darkSurfaceColor,
          isNotNull,
        );

        final multi = resolveTechStack('Python, JS; Rust | Java\n.NET');
        expect(multi.map((t) => t.displayLabel).toList(), [
          'Python',
          'JavaScript',
          'Rust',
          'Java',
          '.NET',
        ]);

        final dedupAliases = resolveTechStack('Python, python, PY');
        expect(dedupAliases.map((t) => t.displayLabel).toList(), ['Python']);

        final distinctVersions = resolveTechStack('Python 2.7, Python 3.12');
        expect(distinctVersions.map((t) => t.displayLabel).toList(), [
          'Python 2.7',
          'Python 3.12',
        ]);

        const longUnknown =
            'UltraLongEnterpriseDistributedServiceMeshOrchestratorToolkitV99';
        final longResolved = resolveTechStack(longUnknown);
        expect(longResolved.single.isKnown, isFalse);
        expect(longResolved.single.displayLabel, longUnknown);
      },
    );
  });

  group('Curated SVG asset integrity', () {
    test(
      'every registered asset exists cleanly on disk and in LICENSES.md',
      () {
        final pubspec = File('pubspec.yaml').readAsStringSync();
        expect(pubspec, contains('- assets/tech_icons/'));

        final licenses = File('assets/tech_icons/LICENSES.md')
            .readAsStringSync();
        expect(licenses, contains('The MIT License (MIT)'));

        final paths = kTechnologyCatalog.map((d) => d.assetPath).toSet();
        expect(paths.length, 44);

        for (final path in paths) {
          final file = File(path);
          expect(file.existsSync(), isTrue, reason: 'Missing $path');
          final content = file.readAsStringSync();
          expect(content.trim(), isNotEmpty, reason: 'Empty $path');
          expect(content, contains('<svg'), reason: 'Invalid XML $path');
          expect(content, contains('viewBox'), reason: 'No viewBox in $path');
          expect(
            RegExp(
              r'<script|\bon[a-z]+\s*=|<foreignObject|<filter|<style|<image|<use|<!ENTITY|<!DOCTYPE|javascript:|data:|(?:xlink:)?href\s*=\s*["\x27]https?://',
              caseSensitive: false,
            ).hasMatch(content),
            isFalse,
            reason: 'Unsafe or unsupported SVG construct in $path',
          );
          expect(
            licenses,
            contains(path.split('/').last),
            reason: 'Missing attribution in LICENSES.md for $path',
          );
        }
      },
    );

    testWidgets('every registered SVG asset loads from rootBundle at runtime', (
      tester,
    ) async {
      final paths = kTechnologyCatalog.map((d) => d.assetPath).toSet();
      for (final path in paths) {
        final raw = await rootBundle.loadString(path);
        expect(raw, contains('<svg'));
      }
    });
  });
}
