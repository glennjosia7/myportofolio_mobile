import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';

@immutable
class TechnologyDefinition {
  const TechnologyDefinition({
    required this.canonicalId,
    required this.displayName,
    required this.aliases,
    required this.assetPath,
    this.darkSurfaceColor,
    this.lightBacking = false,
  });

  final String canonicalId;
  final String displayName;
  final List<String> aliases;
  final String assetPath;
  final Color? darkSurfaceColor;
  final bool lightBacking;
}

@immutable
class ResolvedTechnology {
  const ResolvedTechnology({
    required this.rawLabel,
    required this.displayLabel,
    this.definition,
    this.versionSuffix,
  });

  final String rawLabel;
  final String displayLabel;
  final TechnologyDefinition? definition;
  final String? versionSuffix;

  bool get isKnown => definition != null;
}

const List<TechnologyDefinition> kTechnologyCatalog = [
  TechnologyDefinition(
    canonicalId: 'python',
    displayName: 'Python',
    aliases: ['python', 'py'],
    assetPath: 'assets/tech_icons/python.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'javascript',
    displayName: 'JavaScript',
    aliases: ['javascript', 'js', 'ecmascript', 'es6'],
    assetPath: 'assets/tech_icons/javascript.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'typescript',
    displayName: 'TypeScript',
    aliases: ['typescript', 'ts'],
    assetPath: 'assets/tech_icons/typescript.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'rust',
    displayName: 'Rust',
    aliases: ['rust'],
    assetPath: 'assets/tech_icons/rust.svg',
    darkSurfaceColor: Color(0xFFF6F8FB),
  ),
  TechnologyDefinition(
    canonicalId: 'java',
    displayName: 'Java',
    aliases: ['java'],
    assetPath: 'assets/tech_icons/java.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'go',
    displayName: 'Go',
    aliases: ['go', 'golang'],
    assetPath: 'assets/tech_icons/go.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'c',
    displayName: 'C',
    aliases: ['c'],
    assetPath: 'assets/tech_icons/c.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'cpp',
    displayName: 'C++',
    aliases: ['c++', 'cpp', 'cxx'],
    assetPath: 'assets/tech_icons/cpp.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'csharp',
    displayName: 'C#',
    aliases: ['c#', 'csharp', 'c sharp'],
    assetPath: 'assets/tech_icons/csharp.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'dart',
    displayName: 'Dart',
    aliases: ['dart'],
    assetPath: 'assets/tech_icons/dart.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'flutter',
    displayName: 'Flutter',
    aliases: ['flutter'],
    assetPath: 'assets/tech_icons/flutter.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'django',
    displayName: 'Django',
    aliases: ['django'],
    assetPath: 'assets/tech_icons/django.svg',
    darkSurfaceColor: Color(0xFF44B78B),
  ),
  TechnologyDefinition(
    canonicalId: 'django_rest_framework',
    displayName: 'Django REST Framework',
    aliases: ['django rest framework', 'django drf', 'drf', 'django rest'],
    assetPath: 'assets/tech_icons/django.svg',
    darkSurfaceColor: Color(0xFF44B78B),
  ),
  TechnologyDefinition(
    canonicalId: 'react',
    displayName: 'React',
    aliases: ['react', 'reactjs', 'react.js'],
    assetPath: 'assets/tech_icons/react.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'nodejs',
    displayName: 'Node.js',
    aliases: ['node.js', 'nodejs', 'node'],
    assetPath: 'assets/tech_icons/nodejs.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'html5',
    displayName: 'HTML5',
    aliases: ['html5', 'html 5', 'html'],
    assetPath: 'assets/tech_icons/html5.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'css3',
    displayName: 'CSS3',
    aliases: ['css3', 'css 3', 'css'],
    assetPath: 'assets/tech_icons/css3.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'docker',
    displayName: 'Docker',
    aliases: ['docker'],
    assetPath: 'assets/tech_icons/docker.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'git',
    displayName: 'Git',
    aliases: ['git'],
    assetPath: 'assets/tech_icons/git.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'github',
    displayName: 'GitHub',
    aliases: ['github'],
    assetPath: 'assets/tech_icons/github.svg',
    darkSurfaceColor: Color(0xFFF6F8FB),
  ),
  TechnologyDefinition(
    canonicalId: 'nextjs',
    displayName: 'Next.js',
    aliases: ['next.js', 'nextjs', 'next'],
    assetPath: 'assets/tech_icons/nextjs.svg',
    darkSurfaceColor: Color(0xFFF6F8FB),
  ),
  TechnologyDefinition(
    canonicalId: 'vuejs',
    displayName: 'Vue.js',
    aliases: ['vue.js', 'vuejs', 'vue'],
    assetPath: 'assets/tech_icons/vuejs.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'angular',
    displayName: 'Angular',
    aliases: ['angular', 'angularjs'],
    assetPath: 'assets/tech_icons/angular.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'svelte',
    displayName: 'Svelte',
    aliases: ['svelte'],
    assetPath: 'assets/tech_icons/svelte.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'tailwindcss',
    displayName: 'Tailwind CSS',
    aliases: ['tailwind css', 'tailwind', 'tailwindcss'],
    assetPath: 'assets/tech_icons/tailwindcss.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'bootstrap',
    displayName: 'Bootstrap',
    aliases: ['bootstrap'],
    assetPath: 'assets/tech_icons/bootstrap.svg',
    darkSurfaceColor: Color(0xFF8C68FF),
  ),
  TechnologyDefinition(
    canonicalId: 'flask',
    displayName: 'Flask',
    aliases: ['flask'],
    assetPath: 'assets/tech_icons/flask.svg',
    darkSurfaceColor: Color(0xFFF6F8FB),
  ),
  TechnologyDefinition(
    canonicalId: 'fastapi',
    displayName: 'FastAPI',
    aliases: ['fastapi', 'fast api'],
    assetPath: 'assets/tech_icons/fastapi.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'express',
    displayName: 'Express',
    aliases: ['express', 'expressjs', 'express.js'],
    assetPath: 'assets/tech_icons/express.svg',
    darkSurfaceColor: Color(0xFFF6F8FB),
  ),
  TechnologyDefinition(
    canonicalId: 'spring',
    displayName: 'Spring Boot',
    aliases: ['spring boot', 'spring', 'springboot'],
    assetPath: 'assets/tech_icons/spring.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'php',
    displayName: 'PHP',
    aliases: ['php'],
    assetPath: 'assets/tech_icons/php.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'laravel',
    displayName: 'Laravel',
    aliases: ['laravel'],
    assetPath: 'assets/tech_icons/laravel.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'ruby',
    displayName: 'Ruby',
    aliases: ['ruby'],
    assetPath: 'assets/tech_icons/ruby.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'kotlin',
    displayName: 'Kotlin',
    aliases: ['kotlin'],
    assetPath: 'assets/tech_icons/kotlin.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'swift',
    displayName: 'Swift',
    aliases: ['swift'],
    assetPath: 'assets/tech_icons/swift.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'postgresql',
    displayName: 'PostgreSQL',
    aliases: ['postgresql', 'postgres', 'psql'],
    assetPath: 'assets/tech_icons/postgresql.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'mysql',
    displayName: 'MySQL',
    aliases: ['mysql'],
    assetPath: 'assets/tech_icons/mysql.svg',
    darkSurfaceColor: Color(0xFF4BA3D6),
  ),
  TechnologyDefinition(
    canonicalId: 'sqlite',
    displayName: 'SQLite',
    aliases: ['sqlite', 'sqlite3', 'sqlite 3'],
    assetPath: 'assets/tech_icons/sqlite.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'mongodb',
    displayName: 'MongoDB',
    aliases: ['mongodb', 'mongo'],
    assetPath: 'assets/tech_icons/mongodb.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'redis',
    displayName: 'Redis',
    aliases: ['redis'],
    assetPath: 'assets/tech_icons/redis.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'linux',
    displayName: 'Linux',
    aliases: ['linux'],
    assetPath: 'assets/tech_icons/linux.svg',
    darkSurfaceColor: Color(0xFFF6F8FB),
  ),
  TechnologyDefinition(
    canonicalId: 'bash',
    displayName: 'Bash',
    aliases: ['bash'],
    assetPath: 'assets/tech_icons/bash.svg',
    lightBacking: true,
  ),
  TechnologyDefinition(
    canonicalId: 'kubernetes',
    displayName: 'Kubernetes',
    aliases: ['kubernetes', 'k8s'],
    assetPath: 'assets/tech_icons/kubernetes.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'githubactions',
    displayName: 'GitHub Actions',
    aliases: ['github actions', 'gh actions'],
    assetPath: 'assets/tech_icons/githubactions.svg',
  ),
  TechnologyDefinition(
    canonicalId: 'dotnet',
    displayName: '.NET',
    aliases: ['.net', 'dotnet', '.net core', 'dotnet core'],
    assetPath: 'assets/tech_icons/dotnet.svg',
    darkSurfaceColor: Color(0xFFA78BFA),
  ),
];

final Map<String, TechnologyDefinition> _aliasLookup = {
  for (final def in kTechnologyCatalog)
    for (final alias in def.aliases) alias: def,
};

final _versionedSuffix = RegExp(
  r'^(.+?)\s+(v?\d+(?:\.\d+){0,2}(?:[-+][a-z0-9.]+)?)$',
  caseSensitive: false,
);

String _normalizeKey(String raw) =>
    raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Resolves a single trimmed technology tag strictly via exact alias lookup.
ResolvedTechnology resolveTechnology(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return const ResolvedTechnology(rawLabel: '', displayLabel: '');
  }

  final key = _normalizeKey(trimmed);
  if (key == 'python3') {
    final python = _aliasLookup['python']!;
    return ResolvedTechnology(
      rawLabel: trimmed,
      displayLabel: '${python.displayName} 3',
      definition: python,
      versionSuffix: '3',
    );
  }

  final exact = _aliasLookup[key];
  if (exact != null) {
    return ResolvedTechnology(
      rawLabel: trimmed,
      displayLabel: exact.displayName,
      definition: exact,
    );
  }

  final versionMatch = _versionedSuffix.firstMatch(trimmed);
  if (versionMatch != null) {
    final baseKey = _normalizeKey(versionMatch.group(1)!);
    final version = versionMatch.group(2)!;
    final baseDef = _aliasLookup[baseKey];
    if (baseDef != null) {
      return ResolvedTechnology(
        rawLabel: trimmed,
        displayLabel: '${baseDef.displayName} $version',
        definition: baseDef,
        versionSuffix: version.toLowerCase(),
      );
    }
  }

  return ResolvedTechnology(
    rawLabel: trimmed,
    displayLabel: trimmed,
    definition: null,
  );
}

/// Parses `techStack` with [parseTechTags] and deduplicates equivalent aliases.
List<ResolvedTechnology> resolveTechStack(String techStack) {
  final rawTags = parseTechTags(techStack);
  if (rawTags.isEmpty) return const [];

  final seen = <String>{};
  final resolved = <ResolvedTechnology>[];
  for (final tag in rawTags) {
    final item = resolveTechnology(tag);
    if (item.displayLabel.isEmpty) continue;
    final dedupKey = item.definition == null
        ? 'unknown|${_normalizeKey(item.displayLabel)}'
        : '${item.definition!.canonicalId}|${item.versionSuffix ?? ''}';
    if (seen.add(dedupKey)) {
      resolved.add(item);
    }
  }
  return resolved;
}
