const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats date-only `YYYY-MM-DD` strings without local timezone conversion.
String formatDisplayDate(String raw) {
  final trimmed = raw.trim();
  final parts = trimmed.split('-');
  if (parts.length != 3) return trimmed;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return trimmed;
  if (month < 1 || month > 12 || day < 1 || day > 31) return trimmed;
  return '$day ${_monthNames[month - 1]} $year';
}

/// Splits clear list delimiters while keeping single or compound names intact.
List<String> parseTechTags(String techStack) {
  final trimmed = techStack.trim();
  if (trimmed.isEmpty) return const [];
  final parts = trimmed
      .split(RegExp(r'[,;•|\n]+'))
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
  return parts.isEmpty ? [trimmed] : parts;
}

/// Derives a 1-2 character uppercase monogram from an actual project title.
String projectMonogram(String title) {
  final words = title
      .trim()
      .split(RegExp(r'[\s_\-]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return 'PR';
  if (words.length >= 2) {
    final first = String.fromCharCode(words[0].runes.first);
    final second = String.fromCharCode(words[1].runes.first);
    return '$first$second'.toUpperCase();
  }
  final word = words.first;
  final camel = RegExp(r'[A-Z]').allMatches(word).toList();
  if (camel.length >= 2) {
    return '${camel[0].group(0)!}${camel[1].group(0)!}'.toUpperCase();
  }
  final chars = word.runes.take(2).map(String.fromCharCode).join();
  return chars.toUpperCase();
}
