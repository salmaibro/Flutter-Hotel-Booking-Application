import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _busy = false;

  Future<void> _pay() async {
    setState(() => _busy = true);
    try {
      await AppScope.of(context).createBooking();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: DreamStayColors.green,
            size: 48,
          ),
          title: const Text('Booking confirmed!'),
          content: const Text('Your booking was saved to your account.'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('View reservations'),
            ),
          ],
        ),
      );
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/reservations',
          (route) => route.settings.name == '/home',
        );
      }
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hotel = controller.selectedHotel;
    return AppScaffold(
      title: 'Payment',
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 150,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1679E8), DreamStayColors.darkBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.credit_card, color: Colors.white),
                    Text(
                      'CARD',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const Text(
                  '••••  ••••  ••••  1234',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.userName.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Text(
                      'VISA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading('Payment Method'),
          const SizedBox(height: 8),
          _PaymentChoice(
            title: 'Credit / Debit Card',
            icon: Icons.credit_card,
            value: controller.paymentMethod,
            onSelect: controller.setPaymentMethod,
          ),
          _PaymentChoice(
            title: 'PayPal',
            icon: Icons.account_balance_wallet_outlined,
            value: controller.paymentMethod,
            onSelect: controller.setPaymentMethod,
          ),
          _PaymentChoice(
            title: 'Mobile Money',
            icon: Icons.phone_android,
            value: controller.paymentMethod,
            onSelect: controller.setPaymentMethod,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DreamStayColors.paleBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                HotelImage(
                  hotel: hotel,
                  height: 54,
                  width: 66,
                  borderRadius: 9,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    '${hotel.name}\n${controller.nights} nights · ${controller.guests} guests',
                    style: const TextStyle(height: 1.5),
                  ),
                ),
                Text(
                  '\$${controller.bookingTotal}',
                  style: const TextStyle(
                    color: DreamStayColors.blue,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: _busy
                ? 'Confirming…'
                : 'Confirm booking · \$${controller.bookingTotal}',
            onPressed: _busy ? null : _pay,
            icon: Icons.lock_outline,
          ),
          const SizedBox(height: 10),
          const Text(
            'No payment details are collected or processed.',
            textAlign: TextAlign.center,
            style: TextStyle(color: DreamStayColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({
    required this.title,
    required this.icon,
    required this.value,
    required this.onSelect,
  });

  final String title;
  final IconData icon;
  final String value;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => RadioGroup<String>(
    groupValue: value,
    onChanged: (selected) {
      if (selected != null) onSelect(selected);
    },
    child: Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      child: RadioListTile<String>(
        value: title,
        activeColor: DreamStayColors.blue,
        title: Text(title),
        secondary: Icon(icon, color: DreamStayColors.blue),
      ),
    ),
  );
}
