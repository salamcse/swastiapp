import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/patient.dart';
import '../../../widgets/paged_list_controller.dart';
import '../../../widgets/paged_list_view.dart';
import '../patient_repository.dart';

class PatientsScreen extends ConsumerStatefulWidget {
  const PatientsScreen({super.key});

  @override
  ConsumerState<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends ConsumerState<PatientsScreen> {
  late final PagedListController<Patient> _controller;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(patientRepositoryProvider);
    _controller = PagedListController<Patient>(fetchPage: repo.list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Patients')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await context.push<bool>('/patients/new');
          if (created == true) _controller.refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: PagedListView<Patient>(
        controller: _controller,
        showSearch: true,
        searchHint: 'Search by name, code or phone',
        emptyMessage: 'No patients found.',
        itemBuilder: (context, patient) => Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(patient.name),
            subtitle: Text('${patient.patientCode} · ${patient.phone}'),
            trailing: patient.isActive ? null : const Icon(Icons.block, color: Colors.grey),
            onTap: () => context.push('/patients/${patient.id}'),
          ),
        ),
      ),
    );
  }
}
