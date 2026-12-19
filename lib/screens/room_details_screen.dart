import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class RoomDetailsScreen extends StatelessWidget {
  const RoomDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hotel = controller.selectedHotel;
    final selectedRoom = controller.selectedRoom;
    return AppScaffold(
      title: 'Select Room',
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          HotelImage(
            hotel: hotel,
            room: true,
            roomOption: selectedRoom,
            height: 240,
            width: double.infinity,
            borderRadius: 20,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedRoom?.name ?? 'No rooms available',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      hotel.name,
                      style: const TextStyle(color: DreamStayColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.star, color: Color(0xFFFFB928)),
              Text('${hotel.rating}'),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            selectedRoom == null
                ? 'No room accommodates ${controller.guests} guests'
                : '\$${selectedRoom.pricePerNight} / night',
            style: const TextStyle(
              fontSize: 20,
              color: DreamStayColors.blue,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeading('Available rooms'),
          const SizedBox(height: 8),
          ...controller.availableRooms.map(
            (room) => _RoomOption(
              room: room,
              selected: room.id == selectedRoom?.id,
              onTap: () => controller.selectRoom(room),
            ),
          ),
          if (controller.availableRooms.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No rooms fit this guest count.'),
            ),
          const SizedBox(height: 12),
          const Text(
            'Spacious room with a comfortable bed, private bathroom and thoughtful details to make your stay relaxing.',
            style: TextStyle(color: DreamStayColors.muted, height: 1.45),
          ),
          const SizedBox(height: 16),
          const SectionHeading('Room includes'),
          const SizedBox(height: 8),
          const _Feature(Icons.wifi, 'Free WiFi'),
          const _Feature(Icons.ac_unit, 'Air Conditioning'),
          const _Feature(Icons.free_breakfast, 'Breakfast Included'),
          const _Feature(Icons.king_bed_outlined, 'King bed'),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Guests',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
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
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Continue to Booking',
            onPressed: selectedRoom == null
                ? null
                : () => Navigator.pushNamed(context, '/booking'),
          ),
        ],
      ),
    );
  }
}

class _RoomOption extends StatelessWidget {
  const _RoomOption({
    required this.room,
    required this.selected,
    required this.onTap,
  });

  final HotelRoom room;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    color: selected ? const Color(0xFFEAF3FF) : Colors.white,
    child: ListTile(
      onTap: onTap,
      title: Text(
        room.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text('Up to ${room.guestCapacity} guests'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '\$${room.pricePerNight}/night',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 8),
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: DreamStayColors.blue,
          ),
        ],
      ),
    ),
  );
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 19, color: DreamStayColors.green),
        const SizedBox(width: 9),
        Text(label, style: const TextStyle(color: DreamStayColors.ink)),
      ],
    ),
  );
}
