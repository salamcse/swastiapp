/// Mirrors app/Support/Roles.php and the role gates in routes/api.php on the
/// bdhealthplus_new backend. Keep these in sync with the Laravel source of
/// truth — the UI only *hides* actions the API would reject anyway.
class Roles {
  static const superAdmin = 'super_admin';
  static const operationsManager = 'operations_manager';
  static const bookingManager = 'booking_manager';
  static const pathologyCoordinator = 'pathology_coordinator';
  static const radiologyCoordinator = 'radiology_coordinator';
  static const nursingCoordinator = 'nursing_coordinator';
  static const consultationCoordinator = 'consultation_coordinator';
  static const accountsManager = 'accounts_manager';
  static const hrAdminManager = 'hr_admin_manager';
  static const bookingExecutive = 'booking_executive';
  static const supportExecutive = 'support_executive';
  static const serviceProvider = 'service_provider';

  static const Map<String, String> labels = {
    superAdmin: 'Super Admin / CEO',
    operationsManager: 'Operations Manager',
    bookingManager: 'Booking & Customer Service Manager',
    pathologyCoordinator: 'Pathology Coordinator',
    radiologyCoordinator: 'Radiology Coordinator',
    nursingCoordinator: 'Nursing Coordinator',
    consultationCoordinator: 'Doctor / Consultation Coordinator',
    accountsManager: 'Accounts & Finance Manager',
    hrAdminManager: 'HR & Admin Manager',
    bookingExecutive: 'Booking Executive',
    supportExecutive: 'Customer Support Executive',
    serviceProvider: 'Service Provider',
  };

  // Role groups below mirror the `role:` middleware groups in routes/api.php
  // exactly, so the mobile UI only shows what the API will actually allow.

  static const patients = [
    superAdmin, operationsManager, bookingManager, bookingExecutive,
    pathologyCoordinator, radiologyCoordinator, nursingCoordinator,
    consultationCoordinator, accountsManager, supportExecutive,
  ];

  static const bookings = patients; // identical group in routes/api.php

  static const pathology = [superAdmin, operationsManager, pathologyCoordinator];
  static const radiology = [superAdmin, operationsManager, radiologyCoordinator];
  static const nursing = [superAdmin, operationsManager, nursingCoordinator];
  static const consultations = [superAdmin, operationsManager, consultationCoordinator];

  static const providers = [
    superAdmin, operationsManager, bookingManager,
    pathologyCoordinator, radiologyCoordinator, nursingCoordinator,
    consultationCoordinator, accountsManager, hrAdminManager,
  ];

  static const finance = [superAdmin, accountsManager];

  static const bookingCancel = [superAdmin, operationsManager, bookingManager];
  static const bookingDueException = [superAdmin, operationsManager, accountsManager];

  static bool any(List<String> userRoles, List<String> allowed) =>
      userRoles.any(allowed.contains);
}
