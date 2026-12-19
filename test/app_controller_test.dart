import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hotel/models/hotel.dart';
import 'package:flutter_hotel/services/app_controller.dart';

void main() {
  test('booking dates and guest limits are calculated', () async {
    final controller = AppController();
    final checkIn = DateTime(2027, 3, 10);
    final checkOut = DateTime(2027, 3, 13);

    controller.setDates(checkIn, checkOut);
    controller.setGuests(20);
    controller.selectHotel(demoHotels.first);

    expect(controller.nights, 3);
    expect(controller.guests, 10);
    expect(controller.bookingTotal, 750);
  });

  test(
    'room options fit guests and booking retains the selected price snapshot',
    () async {
      final controller = AppController();
      final hotel = demoHotels.first;

      expect(demoHotels.every((hotel) => hotel.rooms.length == 4), isTrue);
      controller.setGuests(3);
      expect(controller.availableRooms, hasLength(3));
      expect(controller.selectedRoom?.guestCapacity, greaterThanOrEqualTo(3));

      final selectedRoom = hotel.rooms.singleWhere(
        (room) => room.guestCapacity == 6,
      );
      controller.selectRoom(selectedRoom);
      controller.setDates(DateTime(2027, 3, 10), DateTime(2027, 3, 13));
      expect(controller.bookingTotal, 585);

      expect(controller.selectedRoom?.id, selectedRoom.id);
      expect(controller.selectedRoom?.guestCapacity, 6);
      expect(controller.selectedRoom?.pricePerNight, 195);
      expect(controller.bookingTotal, 585);
    },
  );
}
