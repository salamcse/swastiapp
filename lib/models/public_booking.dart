import '../core/paginated.dart';

class PublicDoctor {
  final int id;
  final String name;
  final int specialtyId;
  final String? specialtyName;
  final String? designation;
  final String? qualifications;
  final String? photo;
  final int? experienceYears;
  final double consultationFee;
  final String consultationMode;
  final List<String> availableDays;

  PublicDoctor({
    required this.id,
    required this.name,
    required this.specialtyId,
    this.specialtyName,
    this.designation,
    this.qualifications,
    this.photo,
    this.experienceYears,
    required this.consultationFee,
    required this.consultationMode,
    required this.availableDays,
  });

  factory PublicDoctor.fromJson(Map<String, dynamic> json) => PublicDoctor(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        specialtyId: json['specialty_id'] as int? ?? 0,
        specialtyName: (json['specialty'] as Map?)?['name'] as String?,
        designation: json['designation'] as String?,
        qualifications: json['qualifications'] as String?,
        photo: json['photo'] as String?,
        experienceYears: json['experience_years'] as int?,
        consultationFee: parseMoney(json['consultation_fee']),
        consultationMode: json['consultation_mode']?.toString() ?? '',
        availableDays: (json['available_days'] as List? ?? []).map((e) => e.toString()).toList(),
      );
}

class DaySlotRange {
  final String start;
  final String end;
  DaySlotRange({required this.start, required this.end});

  factory DaySlotRange.fromJson(Map<String, dynamic> json) => DaySlotRange(
        start: json['start']?.toString() ?? '',
        end: json['end']?.toString() ?? '',
      );
}

class DoctorScheduleSlot {
  final int id;
  final String availableDate;
  final String startTime;
  final String endTime;
  final int slotDuration;

  DoctorScheduleSlot({
    required this.id,
    required this.availableDate,
    required this.startTime,
    required this.endTime,
    required this.slotDuration,
  });

  factory DoctorScheduleSlot.fromJson(Map<String, dynamic> json) {
    final rawDate = json['available_date']?.toString() ?? '';
    return DoctorScheduleSlot(
      id: json['id'] as int,
      availableDate: rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate,
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      slotDuration: json['slot_duration'] as int? ?? 30,
    );
  }
}

class DoctorDetail {
  final int id;
  final String name;
  final int specialtyId;
  final String? specialtyName;
  final String? designation;
  final String? qualifications;
  final String? bmdcNumber;
  final String? bio;
  final String? photo;
  final int? experienceYears;
  final double consultationFee;
  final String consultationMode;
  final List<String> availableDays;
  final Map<String, List<DaySlotRange>> dayTimeSlots;
  final List<DoctorScheduleSlot> schedules;

  DoctorDetail({
    required this.id,
    required this.name,
    required this.specialtyId,
    this.specialtyName,
    this.designation,
    this.qualifications,
    this.bmdcNumber,
    this.bio,
    this.photo,
    this.experienceYears,
    required this.consultationFee,
    required this.consultationMode,
    required this.availableDays,
    required this.dayTimeSlots,
    required this.schedules,
  });

  factory DoctorDetail.fromJson(Map<String, dynamic> json) {
    final rawDayTimeSlots = json['day_time_slots'] as Map? ?? {};
    final dayTimeSlots = <String, List<DaySlotRange>>{};
    rawDayTimeSlots.forEach((key, value) {
      dayTimeSlots[key.toString()] =
          (value as List? ?? []).map((e) => DaySlotRange.fromJson(e as Map<String, dynamic>)).toList();
    });

    return DoctorDetail(
      id: json['id'] as int,
      name: json['name']?.toString() ?? '',
      specialtyId: json['specialty_id'] as int? ?? 0,
      specialtyName: (json['specialty'] as Map?)?['name'] as String?,
      designation: json['designation'] as String?,
      qualifications: json['qualifications'] as String?,
      bmdcNumber: json['bmdc_number'] as String?,
      bio: json['bio'] as String?,
      photo: json['photo'] as String?,
      experienceYears: json['experience_years'] as int?,
      consultationFee: parseMoney(json['consultation_fee']),
      consultationMode: json['consultation_mode']?.toString() ?? 'online',
      availableDays: (json['available_days'] as List? ?? []).map((e) => e.toString()).toList(),
      dayTimeSlots: dayTimeSlots,
      schedules: (json['schedules'] as List? ?? [])
          .map((e) => DoctorScheduleSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HealthPackageOption {
  final int id;
  final String name;
  final double price;

  HealthPackageOption({required this.id, required this.name, required this.price});

  factory HealthPackageOption.fromJson(Map<String, dynamic> json) => HealthPackageOption(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        price: parseMoney(json['price']),
      );
}

class LabTestItem {
  final int id;
  final String name;
  final String? code;
  final String? category;
  final String? sampleType;
  final String? turnaround;
  final bool requiresFasting;
  final double price;
  final double homeCollectionFee;

  LabTestItem({
    required this.id,
    required this.name,
    this.code,
    this.category,
    this.sampleType,
    this.turnaround,
    required this.requiresFasting,
    required this.price,
    required this.homeCollectionFee,
  });

  factory LabTestItem.fromJson(Map<String, dynamic> json) => LabTestItem(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        code: json['code'] as String?,
        category: json['category'] as String?,
        sampleType: json['sample_type'] as String?,
        turnaround: json['turnaround'] as String?,
        requiresFasting: json['requires_fasting'] as bool? ?? false,
        price: parseMoney(json['price']),
        homeCollectionFee: parseMoney(json['home_collection_fee']),
      );
}

class PublicBookingReceipt {
  final String bookingCode;
  final String serviceType;
  final String status;
  final String? preferredDate;
  final String? preferredTime;
  final double totalAmount;

  PublicBookingReceipt({
    required this.bookingCode,
    required this.serviceType,
    required this.status,
    this.preferredDate,
    this.preferredTime,
    required this.totalAmount,
  });

  factory PublicBookingReceipt.fromJson(Map<String, dynamic> json) => PublicBookingReceipt(
        bookingCode: json['booking_code']?.toString() ?? '',
        serviceType: json['service_type']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        preferredDate: json['preferred_date'] as String?,
        preferredTime: json['preferred_time'] as String?,
        totalAmount: parseMoney(json['total_amount']),
      );
}

class TrackedBooking {
  final String bookingCode;
  final String serviceType;
  final String type;
  final String status;
  final String? preferredDate;
  final String? preferredTime;
  final String? serviceArea;
  final String? patientAddress;
  final String? providerName;
  final String? providerType;

  TrackedBooking({
    required this.bookingCode,
    required this.serviceType,
    required this.type,
    required this.status,
    this.preferredDate,
    this.preferredTime,
    this.serviceArea,
    this.patientAddress,
    this.providerName,
    this.providerType,
  });

  factory TrackedBooking.fromJson(Map<String, dynamic> json) => TrackedBooking(
        bookingCode: json['booking_code']?.toString() ?? '',
        serviceType: json['service_type']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        preferredDate: json['preferred_date'] as String?,
        preferredTime: json['preferred_time'] as String?,
        serviceArea: json['service_area'] as String?,
        patientAddress: json['patient_address'] as String?,
        providerName: (json['provider'] as Map?)?['name'] as String?,
        providerType: (json['provider'] as Map?)?['type'] as String?,
      );
}
