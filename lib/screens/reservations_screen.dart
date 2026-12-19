import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  Future<void> _cancel(BuildContext context, HotelBooking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel reservation?'),
        content: Text('Cancel your stay at ${booking.hotelName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await AppScope.of(context).cancelBooking(booking);
    } catch (error) {
      if (context.mounted) showAppError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AppScaffold(
      title: 'My Reservations',
      showBottomNavigation: true,
      bottomIndex: 2,
      actions: [
        IconButton(
          tooltip: 'Refresh reservations',
          onPressed: controller.loadBookings,
          icon: const Icon(Icons.calendar_month),
        ),
      ],
      body: controller.bookings.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.luggage_outlined,
                      size: 64,
                      color: DreamStayColors.blue,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'No reservations yet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your confirmed hotel bookings will show up here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: DreamStayColors.muted),
                    ),
                    const SizedBox(height: 18),
                    PrimaryButton(
                      label: 'Explore hotels',
                      onPressed: () => Navigator.pushNamed(context, '/search'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: controller.bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final booking = controller.bookings[index];
                return _ReservationCard(
                  booking: booking,
                  onDetails: () {
                    Hotel? hotel;
                    for (final item in controller.hotels) {
                      if (item.id == booking.hotelId) {
                        hotel = item;
                        break;
                      }
                    }
                    if (hotel != null) {
                      controller.selectHotel(hotel);
                      Navigator.pushNamed(context, '/hotel');
                    }
                  },
                  onCancel: booking.status == 'Confirmed'
                      ? () => _cancel(context, booking)
                      : null,
                );
              },
            ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.booking,
    required this.onDetails,
    required this.onCancel,
  });

  final HotelBooking booking;
  final VoidCallback onDetails;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [BoxShadow(color: Color(0x0B15284A), blurRadius: 12)],
    ),
    child: Column(
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.network(
                booking.imageUrl,
                height: 78,
                width: 86,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  height: 78,
                  width: 86,
                  child: ColoredBox(
                    color: DreamStayColors.paleBlue,
                    child: Icon(Icons.hotel, color: DreamStayColors.blue),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.hotelName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatDate(booking.checkIn)} – ${formatDate(booking.checkOut)}',
                    style: const TextStyle(
                      color: DreamStayColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${booking.roomName} · \$${booking.roomPricePerNight}/night',
                    style: const TextStyle(
                      color: DreamStayColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: booking.status == 'Confirmed'
                          ? const Color(0xFFE2F6EF)
                          : const Color(0xFFFFECE8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      booking.status,
                      style: TextStyle(
                        color: booking.status == 'Confirmed'
                            ? DreamStayColors.green
                            : Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onDetails,
                child: const Text('View Details'),
              ),
            ),
            if (onCancel != null) ...[
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}
