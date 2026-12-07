import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/provider.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../../../widgets/status_chip.dart';
import '../provider_repository.dart';

class ProvidersScreen extends ConsumerStatefulWidget {
  const ProvidersScreen({super.key});

  @override
  ConsumerState<ProvidersScreen> createState() => _ProvidersScreenState();
}

class _ProvidersScreenState extends ConsumerState<ProvidersScreen> {
  late final PagedListController<ServiceProvider> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(providerRepositoryProvider);
    _controller = PagedListController<ServiceProvider>(fetchPage: repo.list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Providers')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await context.push<bool>('/providers/new');
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: PagedListView<ServiceProvider>(
        controller: _controller,
        showSearch: true,
        searchHint: 'Search providers',
        emptyMessage: 'No providers found.',
        itemBuilder: (context, provider) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(provider.name),
            subtitle: Text('${provider.providerCode} · ${provider.type}'),
            trailing: StatusChip(provider.availabilityStatus),
            onTap: () async {
              await context.push('/providers/${provider.id}');
              _controller.refresh();
            },
          ),
        ),
      ),
    );
  }
}
