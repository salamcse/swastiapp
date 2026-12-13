import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/screens/doctor_register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/nurse_register_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/two_factor_screen.dart';
import '../features/auth/screens/welcome_screen.dart';
import '../features/booking/screens/book_doctor_screen.dart';
import '../features/booking/screens/book_test_screen.dart';
import '../features/booking/screens/booking_confirmation_screen.dart';
import '../features/booking/screens/track_order_screen.dart';
import '../features/bookings/screens/booking_detail_screen.dart';
import '../features/bookings/screens/booking_form_screen.dart';
import '../features/bookings/screens/bookings_screen.dart';
import '../features/clinical/screens/consultation_screen.dart';
import '../features/clinical/screens/nursing_screen.dart';
import '../features/clinical/screens/pathology_screen.dart';
import '../features/clinical/screens/radiology_screen.dart';
import '../features/dashboard/home_screen.dart';
import '../features/doctor/screens/doctor_portal_screen.dart';
import '../features/doctor/screens/prescription_print_screen.dart';
import '../features/finance/screens/commissions_screen.dart';
import '../features/finance/screens/expenses_screen.dart';
import '../features/finance/screens/finance_reports_screen.dart';
import '../features/finance/screens/invoice_detail_screen.dart';
import '../features/finance/screens/invoice_form_screen.dart';
import '../features/finance/screens/invoices_screen.dart';
import '../features/finance/screens/payments_screen.dart';
import '../features/finance/screens/payouts_screen.dart';
import '../features/patients/screens/patient_detail_screen.dart';
import '../features/patients/screens/patient_form_screen.dart';
import '../features/patients/screens/patients_screen.dart';
import '../features/providers_admin/screens/provider_detail_screen.dart';
import '../features/providers_admin/screens/provider_form_screen.dart';
import '../features/providers_admin/screens/providers_screen.dart';
import '../features/service_provider/screens/assignment_detail_screen.dart';
import '../features/service_provider/screens/assignments_screen.dart';
import '../models/booking_assignment.dart';
import '../models/patient.dart';
import '../models/provider.dart';
import '../models/public_booking.dart';
import 'providers.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authControllerProvider, (previous, next) {
    if (previous?.status != next.status) refreshNotifier.notify();
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      const publicLocations = [
        '/welcome',
        '/login',
        '/forgot-password',
        '/reset-password',
        '/doctor-register',
        '/nurse-register',
        '/book-test',
        '/book-doctor',
        '/booking-confirmation',
        '/track-order',
      ];

      if (auth.status == AuthStatus.unknown) {
        return loc == '/splash' ? null : '/splash';
      }
      if (auth.status == AuthStatus.authenticating) {
        return null;
      }
      if (auth.status == AuthStatus.twoFactorRequired) {
        return loc == '/two-factor' ? null : '/two-factor';
      }
      if (auth.status == AuthStatus.unauthenticated) {
        return publicLocations.contains(loc) ? null : '/welcome';
      }
      // AuthStatus.authenticated
      if (loc == '/welcome' || loc == '/login' || loc == '/splash' || loc == '/two-factor') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          final roleParam = state.uri.queryParameters['role'];
          final role = LoginRole.values.firstWhere(
            (r) => r.name == roleParam,
            orElse: () => LoginRole.admin,
          );
          return LoginScreen(role: role);
        },
      ),
      GoRoute(path: '/two-factor', builder: (context, state) => const TwoFactorScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/doctor-register', builder: (context, state) => const DoctorRegisterScreen()),
      GoRoute(path: '/nurse-register', builder: (context, state) => const NurseRegisterScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordScreen(
          token: state.uri.queryParameters['token'],
          email: state.uri.queryParameters['email'],
        ),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),

      // Public self-service booking — no login needed, same as the website.
      GoRoute(path: '/book-test', builder: (context, state) => const BookTestScreen()),
      GoRoute(path: '/book-doctor', builder: (context, state) => const BookDoctorScreen()),
      GoRoute(
        path: '/booking-confirmation',
        builder: (context, state) => BookingConfirmationScreen(receipt: state.extra as PublicBookingReceipt),
      ),
      GoRoute(path: '/track-order', builder: (context, state) => const TrackOrderScreen()),

      // Service provider self-service.
      GoRoute(path: '/assignments', builder: (context, state) => const AssignmentsScreen()),
      GoRoute(
        path: '/assignments/detail',
        builder: (context, state) => AssignmentDetailScreen(assignment: state.extra as BookingAssignment),
      ),

      // Doctor Portal (Booked Patients, Digital Rx Pad, Prescriptions History, Print).
      GoRoute(
        path: '/doctor',
        builder: (context, state) {
          final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
          return DoctorPortalScreen(initialTab: tab);
        },
      ),
      GoRoute(
        path: '/doctor/prescriptions/:id/print',
        builder: (context, state) => PrescriptionPrintScreen(
          prescriptionId: int.parse(state.pathParameters['id']!),
        ),
      ),

      // Patients.
      GoRoute(path: '/patients', builder: (context, state) => const PatientsScreen()),
      GoRoute(path: '/patients/new', builder: (context, state) => const PatientFormScreen()),
      GoRoute(
        path: '/patients/:id',
        builder: (context, state) => PatientDetailScreen(patientId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/patients/:id/edit',
        builder: (context, state) => PatientFormScreen(patient: state.extra as Patient?),
      ),

      // Bookings.
      GoRoute(path: '/bookings', builder: (context, state) => const BookingsScreen()),
      GoRoute(path: '/bookings/new', builder: (context, state) => const BookingFormScreen()),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) => BookingDetailScreen(bookingId: int.parse(state.pathParameters['id']!)),
      ),

      // Clinical operations.
      GoRoute(path: '/pathology', builder: (context, state) => const PathologyScreen()),
      GoRoute(path: '/radiology', builder: (context, state) => const RadiologyScreen()),
      GoRoute(path: '/nursing', builder: (context, state) => const NursingScreen()),
      GoRoute(path: '/consultations', builder: (context, state) => const ConsultationScreen()),

      // Providers.
      GoRoute(path: '/providers', builder: (context, state) => const ProvidersScreen()),
      GoRoute(path: '/providers/new', builder: (context, state) => const ProviderFormScreen()),
      GoRoute(
        path: '/providers/:id',
        builder: (context, state) => ProviderDetailScreen(providerId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/providers/:id/edit',
        builder: (context, state) => ProviderFormScreen(provider: state.extra as ServiceProvider?),
      ),

      // Finance.
      GoRoute(path: '/finance/invoices', builder: (context, state) => const InvoicesScreen()),
      GoRoute(path: '/finance/invoices/new', builder: (context, state) => const InvoiceFormScreen()),
      GoRoute(
        path: '/finance/invoices/:id',
        builder: (context, state) => InvoiceDetailScreen(invoiceId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(path: '/finance/payments', builder: (context, state) => const PaymentsScreen()),
      GoRoute(path: '/finance/expenses', builder: (context, state) => const ExpensesScreen()),
      GoRoute(path: '/finance/commissions', builder: (context, state) => const CommissionsScreen()),
      GoRoute(path: '/finance/payouts', builder: (context, state) => const PayoutsScreen()),
      GoRoute(path: '/finance/reports', builder: (context, state) => const FinanceReportsScreen()),
    ],
  );
});
