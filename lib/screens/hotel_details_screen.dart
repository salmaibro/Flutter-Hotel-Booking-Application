import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class HotelDetailsScreen extends StatelessWidget {
  const HotelDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hotel = controller.selectedHotel;
    final amenityIcons = <String, IconData>{
      'Free WiFi': Icons.wifi,
      'Pool': Icons.pool,
      'Parking': Icons.local_parking,
      'Spa': Icons.spa,
      'Beach access': Icons.beach_access,
      'Restaurant': Icons.restaurant,
      'Gym': Icons.fitness_center,
      'Breakfast': Icons.free_breakfast,
      'Workspace': Icons.desk,
      'Family rooms': Icons.family_restroom,
      'Garden': Icons.yard,
    };

    return AppScaffold(
      title: 'Hotel Details',
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
              children: [
                Stack(
                  children: [
                    HotelImage(
                      hotel: hotel,
                      height: 245,
                      width: double.infinity,
                      borderRadius: 22,
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          onPressed: () => controller.toggleFavorite(hotel),
                          icon: Icon(
                            controller.isFavorite(hotel)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: controller.isFavorite(hotel)
                                ? Colors.redAccent
                                : DreamStayColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hotel.name,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Icon(Icons.star, color: Color(0xFFFFB928)),
                    Text(
                      '${hotel.rating} (${hotel.reviewCount} reviews)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: DreamStayColors.blue, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${hotel.city}, ${hotel.country}',
                      style: const TextStyle(color: DreamStayColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amenity in hotel.amenities.take(4))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: DreamStayColors.paleBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              amenityIcons[amenity] ?? Icons.check_circle_outline,
                              color: DreamStayColors.blue,
                              size: 17,
                            ),
                            const SizedBox(width: 6),
                            Text(amenity, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                const SectionHeading('Description'),
                const SizedBox(height: 6),
                Text(
                  hotel.description,
                  style: const TextStyle(
                    color: DreamStayColors.muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                const SectionHeading('Popular amenities'),
                const SizedBox(height: 7),
                for (final amenity in hotel.amenities)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      amenityIcons[amenity] ?? Icons.check_circle_outline,
                      color: DreamStayColors.blue,
                    ),
                    title: Text(amenity),
                    dense: true,
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: DreamStayColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: DreamStayColors.ink),
                      children: [
                        TextSpan(
                          text: '\$${hotel.pricePerNight}',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const TextSpan(text: ' / night'),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  label: 'Choose Room',
                  fullWidth: false,
                  onPressed: () => Navigator.pushNamed(context, '/room'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
