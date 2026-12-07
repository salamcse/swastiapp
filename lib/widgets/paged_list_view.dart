import 'package:flutter/material.dart';

import 'paged_list_controller.dart';

/// Renders a [PagedListController] as a scrollable list with pull-to-refresh,
/// infinite scroll, loading/empty/error states, and an optional search field.
class PagedListView<T> extends StatefulWidget {
  final PagedListController<T> controller;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final bool showSearch;
  final String searchHint;

  const PagedListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    this.emptyMessage = 'Nothing to show yet.',
    this.showSearch = false,
    this.searchHint = 'Search…',
  });

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.controller.items.isEmpty) {
      widget.controller.loadFirstPage();
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 200) {
      widget.controller.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onSubmitted: (value) => widget.controller.loadFirstPage(query: value),
            ),
          ),
        Expanded(
          child: AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) {
              final controller = widget.controller;
              if (controller.isLoading && controller.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.error != null && controller.items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(controller.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton(onPressed: controller.refresh, child: const Text('Retry')),
                    ],
                  ),
                );
              }
              if (controller.items.isEmpty) {
                return Center(child: Text(widget.emptyMessage));
              }
              return RefreshIndicator(
                onRefresh: controller.refresh,
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: controller.items.length + (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= controller.items.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return widget.itemBuilder(context, controller.items[index]);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
