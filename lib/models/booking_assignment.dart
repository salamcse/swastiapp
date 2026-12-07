import 'booking.dart';
import 'provider.dart';

class BookingAssignment {
  final int id;
  final int bookingId;
  final Booking? booking;
  final int providerId;
  final ServiceProvider? provider;
  final String assignmentStatus;
  final String? assignedAt;
  final String? acceptedAt;
  final String? rejectedAt;
  final String? rejectionReason;

  BookingAssignment({
    required this.id,
    required this.bookingId,
    this.booking,
    required this.providerId,
    this.provider,
    required this.assignmentStatus,
    this.assignedAt,
    this.acceptedAt,
    this.rejectedAt,
    this.rejectionReason,
  });

  factory BookingAssignment.fromJson(Map<String, dynamic> json) => BookingAssignment(
        id: json['id'] as int,
        bookingId: json['booking_id'] as int,
        booking: json['booking'] is Map ? Booking.fromJson(json['booking'] as Map<String, dynamic>) : null,
        providerId: json['provider_id'] as int,
        provider: json['provider'] is Map
            ? ServiceProvider.fromJson(json['provider'] as Map<String, dynamic>)
            : null,
        assignmentStatus: json['assignment_status']?.toString() ?? '',
        assignedAt: json['assigned_at'] as String?,
        acceptedAt: json['accepted_at'] as String?,
        rejectedAt: json['rejected_at'] as String?,
        rejectionReason: json['rejection_reason'] as String?,
      );

  static const statuses = ['pending', 'accepted', 'rejected', 'in_progress', 'completed', 'cancelled'];
}
