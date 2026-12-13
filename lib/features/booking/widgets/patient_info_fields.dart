import 'package:flutter/material.dart';

import '../../../models/patient.dart';

/// The "Patient Information" block shared by Book a Test and Book a Doctor —
/// mirrors the website's patient form fields/validation exactly (name, age,
/// phone, gender required; email optional; address required only for home
/// visits/collection; notes optional).
class PatientInfoFields extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController age;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController address;
  final TextEditingController notes;
  final String gender;
  final ValueChanged<String> onGenderChanged;
  final bool addressRequired;

  const PatientInfoFields({
    super.key,
    required this.name,
    required this.age,
    required this.phone,
    required this.email,
    required this.address,
    required this.notes,
    required this.gender,
    required this.onGenderChanged,
    this.addressRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Patient information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Patient full name *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 100,
              child: TextFormField(
                controller: age,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile number *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: gender,
                decoration: const InputDecoration(labelText: 'Gender *', border: OutlineInputBorder()),
                items: Patient.genders
                    .map((g) => DropdownMenuItem(value: g, child: Text(g[0].toUpperCase() + g.substring(1))))
                    .toList(),
                onChanged: (v) => onGenderChanged(v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email address (optional)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: address,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: addressRequired ? 'Home address (House, Road, Area) *' : 'Address (House, Road, Area)',
            border: const OutlineInputBorder(),
          ),
          validator: addressRequired ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: notes,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Notes / special instructions (optional)', border: OutlineInputBorder()),
        ),
      ],
    );
  }
}
