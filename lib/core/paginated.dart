/// Wraps Laravel's default `paginate()` JSON envelope:
/// `{"data": [...], "links": {...}, "meta": {current_page, last_page, total, ...}}`
class Paginated<T> {
  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;

  Paginated({required this.items, required this.currentPage, required this.lastPage, required this.total});

  bool get hasMore => currentPage < lastPage;

  factory Paginated.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJson) {
    final rawItems = (json['data'] as List? ?? []).cast<Map<String, dynamic>>();
    final meta = json['meta'] as Map<String, dynamic>? ?? const {};
    return Paginated(
      items: rawItems.map(fromJson).toList(),
      currentPage: meta['current_page'] as int? ?? 1,
      lastPage: meta['last_page'] as int? ?? 1,
      total: meta['total'] as int? ?? rawItems.length,
    );
  }
}

/// Parses Laravel decimal-cast money fields, which serialize as JSON strings
/// (e.g. `"150.00"`), while tolerating a plain number just in case.
double parseMoney(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

int? parseIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
