import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';
import '../core/paginated.dart';

/// Drives a paginated, pull-to-refresh, infinite-scroll list against any
/// Laravel `paginate()` endpoint. One instance per screen; shared by every
/// list module instead of hand-rolling pagination state per screen.
class PagedListController<T> extends ChangeNotifier {
  final Future<Paginated<T>> Function({required int page, String? query}) fetchPage;

  PagedListController({required this.fetchPage});

  final List<T> items = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  int _page = 1;
  String? error;
  String query = '';

  Future<void> loadFirstPage({String? query}) async {
    if (query != null) this.query = query;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final result = await fetchPage(page: 1, query: this.query);
      items.clear();
      items.addAll(result.items);
      _page = result.currentPage;
      hasMore = result.hasMore;
    } catch (e) {
      error = e is ApiException ? e.firstErrorOrMessage : 'Failed to load. Pull to retry.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore || isLoading) return;
    isLoadingMore = true;
    notifyListeners();
    try {
      final result = await fetchPage(page: _page + 1, query: query);
      items.addAll(result.items);
      _page = result.currentPage;
      hasMore = result.hasMore;
    } catch (_) {
      // Swallow — the user can scroll again to retry loading the next page.
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadFirstPage(query: query);

  void replaceItem(bool Function(T) match, T updated) {
    final index = items.indexWhere(match);
    if (index != -1) {
      items[index] = updated;
      notifyListeners();
    }
  }

  void removeWhere(bool Function(T) match) {
    items.removeWhere(match);
    notifyListeners();
  }
}
