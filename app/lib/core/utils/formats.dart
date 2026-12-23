/// Time/text formatting helpers used across features.
library;

/// `HH:MM:SS` (hours unpadded, omitted entirely only never — audiobooks are long).
String fmtHms(int ms) {
  final s = ms ~/ 1000;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(h)}:${two(m)}:${two(sec)}';
}

/// `9h 48m` style duration.
String fmtDuration(int ms) {
  final s = ms ~/ 1000;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

/// `35m 50s` style short duration for chapters.
String fmtShort(int ms) {
  final s = ms ~/ 1000;
  final m = s ~/ 60;
  final sec = s % 60;
  if (m == 0) return '${sec}s';
  if (sec == 0) return '${m}m';
  return '${m}m ${sec}s';
}

/// `CH. 09` mono tag.
String chTag(int idx) => 'CH. ${(idx + 1).toString().padLeft(2, '0')}';

/// Initials for avatar placeholders: "Wren Halloway" → "WH".
String initialsOf(String name) {
  final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}
