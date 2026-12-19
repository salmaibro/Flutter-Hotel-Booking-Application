class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.country,
    required this.pricePerNight,
    required this.rating,
    required this.reviewCount,
    required this.category,
    required this.imageUrl,
    required this.description,
    required this.amenities,
    required this.roomName,
    required this.roomPrice,
    required this.roomImageUrl,
    this.storagePath,
    this.roomStoragePath,
    List<HotelRoom> rooms = const [],
  })
    // The public argument backs the normalized room-list getter.
    // ignore: prefer_initializing_formals
    : _rooms = rooms;

  final String id;
  final String name;
  final String city;
  final String country;
  final int pricePerNight;
  final double rating;
  final int reviewCount;
  final String category;
  final String imageUrl;
  final String description;
  final List<String> amenities;
  final String roomName;
  final int roomPrice;
  final String roomImageUrl;
  final String? storagePath;
  final String? roomStoragePath;
  final List<HotelRoom> _rooms;

  List<HotelRoom> get rooms {
    final defaults = _defaultRooms();
    if (_rooms.isEmpty) return defaults;
    final roomCount = _rooms.length.clamp(0, 4);
    return [..._rooms.take(4), ...defaults.skip(roomCount).take(4 - roomCount)];
  }

  factory Hotel.fromMap(String id, Map<String, dynamic> data) {
    final roomData = data['rooms'] as List<dynamic>? ?? const [];
    final roomName = data['roomName'] as String? ?? 'Deluxe Room';
    final roomPrice = _asInt(
      data['roomPrice'],
      _asInt(data['pricePerNight'], 120),
    );
    final roomImageUrl =
        data['roomImageUrl'] as String? ?? data['imageUrl'] as String? ?? '';
    final baseRooms = _defaultRoomsFor(
      id: id,
      name: roomName,
      price: roomPrice,
      imageUrl: roomImageUrl,
      storagePath: data['roomStoragePath'] as String?,
    );
    final rooms = <HotelRoom>[];
    for (final item in roomData.take(4)) {
      if (item is Map<String, dynamic>) {
        rooms.add(HotelRoom.fromMap(item, fallback: baseRooms[rooms.length]));
      }
    }

    return Hotel(
      id: id,
      name: data['name'] as String? ?? 'DreamStay Hotel',
      city: data['city'] as String? ?? 'Dubai',
      country: data['country'] as String? ?? 'UAE',
      pricePerNight: _asInt(data['pricePerNight'], 120),
      rating: _asDouble(data['rating'], 4.8),
      reviewCount: _asInt(data['reviewCount'], 0),
      category: data['category'] as String? ?? 'Luxury',
      imageUrl: data['imageUrl'] as String? ?? '',
      description: data['description'] as String? ?? 'Enjoy a comfortable stay with thoughtful service and beautiful surroundings.',
      amenities: (data['amenities'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      roomName: roomName,
      roomPrice: roomPrice,
      roomImageUrl: roomImageUrl,
      storagePath: data['storagePath'] as String?,
      roomStoragePath: data['roomStoragePath'] as String?,
      rooms: rooms,
    );
  }

  List<HotelRoom> _defaultRooms() => _defaultRoomsFor(
    id: id,
    name: roomName,
    price: roomPrice,
    imageUrl: roomImageUrl,
    storagePath: roomStoragePath,
  );

  static List<HotelRoom> _defaultRoomsFor({
    required String id,
    required String name,
    required int price,
    required String imageUrl,
    String? storagePath,
  }) {
    const capacities = [2, 4, 6, 10];
    const premiums = [0, 35, 75, 130];
    const additionalNames = [
      'Superior Room',
      'Family Room',
      'Presidential Suite',
    ];
    return List.generate(4, (index) {
      return HotelRoom(
        id: '$id-room-${index + 1}',
        name: index == 0 ? name : additionalNames[index - 1],
        guestCapacity: capacities[index],
        pricePerNight: price + premiums[index],
        imageUrl: imageUrl,
        storagePath: storagePath,
      );
    });
  }

  static int _asInt(Object? value, int fallback) =>
      value is num ? value.toInt() : fallback;

  static double _asDouble(Object? value, double fallback) =>
      value is num ? value.toDouble() : fallback;
}

class HotelRoom {
  const HotelRoom({
    required this.id,
    required this.name,
    required this.guestCapacity,
    required this.pricePerNight,
    required this.imageUrl,
    this.storagePath,
  });

  final String id;
  final String name;
  final int guestCapacity;
  final int pricePerNight;
  final String imageUrl;
  final String? storagePath;

  factory HotelRoom.fromMap(
    Map<String, dynamic> data, {
    required HotelRoom fallback,
  }) {
    return HotelRoom(
      id: data['id'] as String? ?? fallback.id,
      name: data['name'] as String? ?? fallback.name,
      guestCapacity: data['guestCapacity'] is num
          ? (data['guestCapacity'] as num).toInt()
          : fallback.guestCapacity,
      pricePerNight: data['pricePerNight'] is num
          ? (data['pricePerNight'] as num).toInt()
          : fallback.pricePerNight,
      imageUrl: data['imageUrl'] as String? ?? fallback.imageUrl,
      storagePath: data['storagePath'] as String? ?? fallback.storagePath,
    );
  }
}

class HotelBooking {
  const HotelBooking({
    required this.id,
    required this.hotelId,
    required this.hotelName,
    required this.city,
    required this.imageUrl,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.roomId,
    required this.roomName,
    required this.roomCapacity,
    required this.roomPricePerNight,
    required this.totalPrice,
    required this.status,
  });

  final String id;
  final String hotelId;
  final String hotelName;
  final String city;
  final String imageUrl;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final String roomId;
  final String roomName;
  final int roomCapacity;
  final int roomPricePerNight;
  final int totalPrice;
  final String status;
}

const demoHotels = <Hotel>[
  Hotel(
    id: 'grand-palace',
    name: 'Grand Palace Hotel',
    city: 'Dubai',
    country: 'UAE',
    pricePerNight: 120,
    rating: 4.8,
    reviewCount: 524,
    category: 'Luxury',
    imageUrl: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=85',
    description: 'Experience luxury and comfort at Grand Palace Hotel, located in the heart of Dubai. Enjoy thoughtful service, a tranquil pool and easy access to the city.',
    amenities: ['Free WiFi', 'Pool', 'Parking', 'Spa'],
    roomName: 'Deluxe Room',
    roomPrice: 120,
    roomImageUrl: 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1200&q=85',
  ),
  Hotel(
    id: 'beach-resort',
    name: 'Azure Beach Resort',
    city: 'Dubai',
    country: 'UAE',
    pricePerNight: 165,
    rating: 4.9,
    reviewCount: 312,
    category: 'Beach',
    imageUrl: 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1200&q=85',
    description: 'Wake up beside the sea at this relaxed beach resort, with bright rooms, a peaceful pool and dining inspired by local flavors.',
    amenities: ['Beach access', 'Free WiFi', 'Pool', 'Restaurant'],
    roomName: 'Ocean View Room',
    roomPrice: 165,
    roomImageUrl: 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1200&q=85',
  ),
  Hotel(
    id: 'city-lights',
    name: 'City Lights Suites',
    city: 'Istanbul',
    country: 'Türkiye',
    pricePerNight: 98,
    rating: 4.7,
    reviewCount: 208,
    category: 'Business',
    imageUrl: 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=1200&q=85',
    description: 'A smart city retreat designed for productive days and restful evenings, close to major sights and local restaurants.',
    amenities: ['Free WiFi', 'Gym', 'Breakfast', 'Workspace'],
    roomName: 'Executive Suite',
    roomPrice: 145,
    roomImageUrl: 'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?auto=format&fit=crop&w=1200&q=85',
  ),
  Hotel(
    id: 'paris-garden',
    name: 'Paris Garden Hotel',
    city: 'Paris',
    country: 'France',
    pricePerNight: 142,
    rating: 4.6,
    reviewCount: 184,
    category: 'Family',
    imageUrl: 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?auto=format&fit=crop&w=1200&q=85',
    description: 'A welcoming boutique stay featuring spacious family rooms, a quiet garden terrace and effortless access to Paris landmarks.',
    amenities: ['Free WiFi', 'Family rooms', 'Breakfast', 'Garden'],
    roomName: 'Family Suite',
    roomPrice: 185,
    roomImageUrl: 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1200&q=85',
  ),
];
