import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hotel = controller.selectedHotel;
    final room = controller.selectedRoom;
    return AppScaffold(
      title: 'Booking Details',
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                HotelImage(
                  hotel: hotel,
                  height: 84,
                  width: 96,
                  borderRadius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hotel.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${hotel.city}, ${hotel.country}',
                        style: const TextStyle(color: DreamStayColors.muted),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 16,
                            color: Color(0xFFFFB928),
                          ),
                          Text('${hotel.rating}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _BookingDate(
                  title: 'Check In',
                  date: controller.checkIn,
                  onTap: () => pickBookingDates(context, controller),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BookingDate(
                  title: 'Check Out',
                  date: controller.checkOut,
                  onTap: () => pickBookingDates(context, controller),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: DreamStayColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.person_outline, color: DreamStayColors.blue),
                const SizedBox(width: 9),
                const Expanded(child: Text('Guests')),
                IconButton(
                  onPressed: controller.guests > 1
                      ? () => controller.setGuests(controller.guests - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${controller.guests}'),
                IconButton(
                  onPressed: controller.guests < 10
                      ? () => controller.setGuests(controller.guests + 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeading('Price Details'),
          const SizedBox(height: 8),
          _PriceRow(
            '${room?.name ?? 'Room'} × ${controller.nights} nights',
            room == null ? 'Unavailable' : '\$${controller.bookingTotal}',
          ),
          const _PriceRow('Taxes & fees', 'Included'),
          const Divider(height: 24),
          _PriceRow(
            'Total Price',
            room == null ? 'Unavailable' : '\$${controller.bookingTotal}',
            bold: true,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Continue to Payment',
            onPressed: room == null
                ? null
                : () => Navigator.pushNamed(context, '/payment'),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_user, color: DreamStayColors.green, size: 17),
              SizedBox(width: 6),
              Text(
                'Your booking is secure',
                style: TextStyle(color: DreamStayColors.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingDate extends StatelessWidget {
  const _BookingDate({
    required this.title,
    required this.date,
    required this.onTap,
  });

  final String title;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DreamStayColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: DreamStayColors.muted)),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.calendar_month,
                color: DreamStayColors.blue,
                size: 18,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  formatDate(date),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.amount, {this.bold = false});

  final String label;
  final String amount;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: bold ? DreamStayColors.ink : DreamStayColors.muted,
              fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            color: bold ? DreamStayColors.blue : DreamStayColors.ink,
            fontSize: bold ? 21 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
