import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const _categories = [
    ('Luxury Hotels', 'Luxury', Icons.workspace_premium, Color(0xFFFFF3D9)),
    ('Budget Hotels', 'Budget', Icons.business_center, Color(0xFFE5F0FF)),
    ('Beach Resorts', 'Beach', Icons.beach_access, Color(0xFFE2F6EF)),
    ('City Hotels', 'City', Icons.location_city, Color(0xFFF0EAFE)),
    ('Family Hotels', 'Family', Icons.family_restroom, Color(0xFFFFECE8)),
    ('Business Hotels', 'Business', Icons.work_outline, Color(0xFFE9EDFF)),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AppScaffold(
      title: 'Categories',
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Find a stay that fits your trip',
            style: TextStyle(color: DreamStayColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.18,
            ),
            itemBuilder: (context, index) {
              final item = _categories[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/search',
                    arguments: item.$2,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: item.$4,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.$3, color: DreamStayColors.blue, size: 37),
                      const SizedBox(height: 10),
                      Text(
                        item.$1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          SectionHeading(
            'Featured stays',
            action: 'See all',
            onAction: () => Navigator.pushNamed(context, '/search'),
          ),
          for (final hotel in controller.hotels.take(2)) ...[
            const SizedBox(height: 10),
            HotelCard(hotel: hotel, horizontal: true),
          ],
          const SizedBox(height: 16),
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1000&q=85',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .36),
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.all(18),
              alignment: Alignment.bottomLeft,
              child: const Text(
                'Special Offer\nUp to 50% OFF',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
