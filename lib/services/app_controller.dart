import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../models/hotel.dart';

class AppController extends ChangeNotifier {
  bool firebaseReady = false;
  bool isAuthenticated = false;
  String userName = 'Guest';
  String userEmail = '';
  String? notice;
  Hotel selectedHotel = demoHotels.first;
  HotelRoom? selectedRoom = demoHotels.first.rooms.first;
  DateTime checkIn = DateTime.now().add(const Duration(days: 6));
  DateTime checkOut = DateTime.now().add(const Duration(days: 8));
  int guests = 2;
  String paymentMethod = 'Credit / Debit Card';
  List<Hotel> hotels = demoHotels;
  List<HotelBooking> bookings = [];
  final Set<String> favorites = {};

  Future<void> initializeFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
    notice = null;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      userEmail = user.email ?? '';
      userName =
          user.displayName ?? userEmail.split('@').first.replaceAll('.', ' ');
      isAuthenticated = true;
    }
    await loadHotels();
    await loadBookings();
    notifyListeners();
  }

  Future<void> loadHotels() async {
    if (!firebaseReady) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('hotels')
          .get();
      final available = snapshot.docs
          .where((doc) => doc.data()['available'] != false)
          .map((doc) => Hotel.fromMap(doc.id, doc.data()))
          .toList();
      if (available.isNotEmpty) {
        hotels = available;
        if (notice == 'No hotel listings found; showing sample hotels.') {
          notice = null;
        }
      } else {
        hotels = demoHotels;
        notice ??= 'No hotel listings found; showing sample hotels.';
      }
    } on FirebaseException catch (error) {
      notice = 'Could not load hotel listings: ${error.message ?? error.code}';
      hotels = demoHotels;
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user;
    if (user == null) {
      throw StateError('Firebase sign-in completed without a user.');
    }
    userEmail = user.email ?? email.trim();
    userName =
        user.displayName ?? userEmail.split('@').first.replaceAll('.', ' ');
    isAuthenticated = true;
    await loadBookings();
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    if (!kIsWeb) {
      throw UnsupportedError('Google popup sign-in is only available on web.');
    }

    final result = await FirebaseAuth.instance.signInWithPopup(
      GoogleAuthProvider(),
    );
    final user = result.user;
    if (user == null) {
      throw StateError('Google sign-in completed without a user.');
    }

    userEmail = user.email ?? '';
    userName =
        user.displayName ?? userEmail.split('@').first.replaceAll('.', ' ');
    isAuthenticated = true;
    await loadBookings();
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user;
    if (user == null) {
      throw StateError('Firebase registration completed without a user.');
    }
    await user.updateDisplayName(name.trim());
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    userName = name.trim();
    userEmail = email.trim();
    isAuthenticated = true;
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateProfile(String name) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': userEmail,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    userName = name.trim();
    notifyListeners();
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    isAuthenticated = false;
    userName = 'Guest';
    userEmail = '';
    notifyListeners();
  }

  void selectHotel(Hotel hotel) {
    selectedHotel = hotel;
    selectedRoom = _roomForGuests(hotel, guests);
    notifyListeners();
  }

  void setDates(DateTime arrival, DateTime departure) {
    checkIn = arrival;
    checkOut = departure;
    notifyListeners();
  }

  void setGuests(int count) {
    guests = count.clamp(1, 10).toInt();
    if (selectedRoom == null || selectedRoom!.guestCapacity < guests) {
      selectedRoom = _roomForGuests(selectedHotel, guests);
    }
    notifyListeners();
  }

  List<HotelRoom> get availableRooms => selectedHotel.rooms
      .where((room) => room.guestCapacity >= guests)
      .toList();

  void selectRoom(HotelRoom room) {
    final availableRoom = availableRooms
        .where((option) => option.id == room.id)
        .firstOrNull;
    if (availableRoom == null) {
      throw ArgumentError.value(room.id, 'room', 'Room is not available.');
    }
    selectedRoom = availableRoom;
    notifyListeners();
  }

  HotelRoom? _roomForGuests(Hotel hotel, int guestCount) {
    final suitableRooms =
        hotel.rooms.where((room) => room.guestCapacity >= guestCount).toList()
          ..sort((a, b) {
            final capacityOrder = a.guestCapacity.compareTo(b.guestCapacity);
            return capacityOrder != 0
                ? capacityOrder
                : a.pricePerNight.compareTo(b.pricePerNight);
          });
    return suitableRooms.firstOrNull;
  }

  void toggleFavorite(Hotel hotel) {
    if (!favorites.add(hotel.id)) favorites.remove(hotel.id);
    notifyListeners();
  }

  bool isFavorite(Hotel hotel) => favorites.contains(hotel.id);

  void setPaymentMethod(String method) {
    paymentMethod = method;
    notifyListeners();
  }

  int get nights => checkOut.difference(checkIn).inDays;

  int get bookingTotal {
    final room = selectedRoom;
    if (room == null) {
      throw StateError('No room is available for the selected guest count.');
    }
    return room.pricePerNight * nights;
  }

  Future<void> createBooking() async {
    final room = selectedRoom;
    if (room == null || room.guestCapacity < guests) {
      throw StateError('Select a room that accommodates all guests.');
    }
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('Sign in before creating a booking.');
    }
    final data = <String, Object?>{
      'hotelId': selectedHotel.id,
      'hotelName': selectedHotel.name,
      'city': selectedHotel.city,
      'imageUrl': selectedHotel.imageUrl,
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'guests': guests,
      'roomId': room.id,
      'roomName': room.name,
      'roomCapacity': room.guestCapacity,
      'roomPricePerNight': room.pricePerNight,
      'roomImageUrl': room.imageUrl,
      'totalPrice': bookingTotal,
      'status': 'Confirmed',
      'paymentMethod': paymentMethod,
      'createdAt': FieldValue.serverTimestamp(),
    };

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('bookings')
        .add(data);
    bookings.insert(0, _bookingFromMap(doc.id, data));
    notifyListeners();
  }

  Future<void> loadBookings() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (!firebaseReady || userId == null) return;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();
      bookings = snapshot.docs
          .map((doc) => _bookingFromMap(doc.id, doc.data()))
          .toList();
    } on FirebaseException catch (error) {
      notice = 'Could not load reservations: ${error.message ?? error.code}';
    }
    notifyListeners();
  }

  HotelBooking _bookingFromMap(String id, Map<String, Object?> data) {
    final arrival = data['checkIn'];
    final departure = data['checkOut'];
    return HotelBooking(
      id: id,
      hotelId: data['hotelId'] as String? ?? selectedHotel.id,
      hotelName: data['hotelName'] as String? ?? selectedHotel.name,
      city: data['city'] as String? ?? selectedHotel.city,
      imageUrl: data['imageUrl'] as String? ?? selectedHotel.imageUrl,
      checkIn: arrival is Timestamp ? arrival.toDate() : checkIn,
      checkOut: departure is Timestamp ? departure.toDate() : checkOut,
      guests: data['guests'] as int? ?? guests,
      roomId: data['roomId'] as String? ?? '',
      roomName: data['roomName'] as String? ?? selectedHotel.roomName,
      roomCapacity: _asInt(data['roomCapacity'], guests),
      roomPricePerNight: _asInt(
        data['roomPricePerNight'],
        selectedHotel.roomPrice,
      ),
      totalPrice: data['totalPrice'] as int? ?? bookingTotal,
      status: data['status'] as String? ?? 'Confirmed',
    );
  }

  int _asInt(Object? value, int fallback) =>
      value is num ? value.toInt() : fallback;

  Future<void> cancelBooking(HotelBooking booking) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw StateError('Sign in before cancelling a booking.');
    }
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('bookings')
        .doc(booking.id)
        .update({'status': 'Cancelled'});
    final index = bookings.indexWhere((item) => item.id == booking.id);
    if (index >= 0) {
      bookings[index] = HotelBooking(
        id: booking.id,
        hotelId: booking.hotelId,
        hotelName: booking.hotelName,
        city: booking.city,
        imageUrl: booking.imageUrl,
        checkIn: booking.checkIn,
        checkOut: booking.checkOut,
        guests: booking.guests,
        roomId: booking.roomId,
        roomName: booking.roomName,
        roomCapacity: booking.roomCapacity,
        roomPricePerNight: booking.roomPricePerNight,
        totalPrice: booking.totalPrice,
        status: 'Cancelled',
      );
      notifyListeners();
    }
  }

  void showNotice(String message) {
    notice = message;
    notifyListeners();
  }
}
