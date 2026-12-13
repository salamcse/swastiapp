import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_theme.dart';
import '../../../models/public_booking.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final PublicBookingReceipt receipt;
  const BookingConfirmationScreen({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking confirmed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, size: 64, color: Colors.green),
              const SizedBox(height: 16),
              const Text('Your booking has been received!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.brandLight),
                ),
                child: Column(
                  children: [
                    const Text('Booking code', style: TextStyle(color: Colors.grey)),
                    Text(receipt.bookingCode, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.brand)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Service: ${receipt.serviceType}'),
              if (receipt.preferredDate != null) Text('Date: ${receipt.preferredDate} ${receipt.preferredTime ?? ''}'),
              Text('Amount: Tk ${receipt.totalAmount.toStringAsFixed(0)}'),
              const SizedBox(height: 8),
              const Text(
                'Keep this code — you can use it with your phone number to track your order status.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.push('/track-order'),
                child: const Text('Track this order'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.go('/welcome'),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
