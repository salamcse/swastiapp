class Patient {
  final int id;
  final String patientCode;
  final String name;
  final String phone;
  final String? alternativeMobile;
  final String? email;
  final String? gender;
  final String? dateOfBirth;
  final String? address;
  final String? area;
  final String? emergencyContact;
  final String? medicalAlerts;
  final String? referringDoctor;
  final String? notes;
  final bool isActive;
  final int? bookingsCount;
  final int? invoicesCount;
  final int? complaintsCount;
  final String? createdAt;
  final String? updatedAt;

  Patient({
    required this.id,
    required this.patientCode,
    required this.name,
    required this.phone,
    this.alternativeMobile,
    this.email,
    this.gender,
    this.dateOfBirth,
    this.address,
    this.area,
    this.emergencyContact,
    this.medicalAlerts,
    this.referringDoctor,
    this.notes,
    required this.isActive,
    this.bookingsCount,
    this.invoicesCount,
    this.complaintsCount,
    this.createdAt,
    this.updatedAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: json['id'] as int,
        patientCode: json['patient_code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        alternativeMobile: json['alternative_mobile'] as String?,
        email: json['email'] as String?,
        gender: json['gender'] as String?,
        dateOfBirth: json['date_of_birth'] as String?,
        address: json['address'] as String?,
        area: json['area'] as String?,
        emergencyContact: json['emergency_contact'] as String?,
        medicalAlerts: json['medical_alerts'] as String?,
        referringDoctor: json['referring_doctor'] as String?,
        notes: json['notes'] as String?,
        isActive: json['is_active'] as bool? ?? true,
        bookingsCount: json['bookings_count'] as int?,
        invoicesCount: json['invoices_count'] as int?,
        complaintsCount: json['complaints_count'] as int?,
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );

  static const genders = ['male', 'female', 'other'];
}
