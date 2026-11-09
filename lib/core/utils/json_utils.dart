/// Null-safe helpers so parsing never crashes on a missing key.
extension JsonX on Map<String, dynamic> {
  Map<String, dynamic> obj(String key) {
    final v = this[key];
    return v is Map<String, dynamic> ? v : const <String, dynamic>{};
  }

  List<Map<String, dynamic>> objList(String key) {
    final v = this[key];
    return v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];
  }

  String text(String key) => this[key]?.toString() ?? '';
}

/// "<format>2 pending actions</format>" -> "2 pending actions"
String stripTags(String s) => s.replaceAll(RegExp(r'<[^>]*>'), '').trim();
