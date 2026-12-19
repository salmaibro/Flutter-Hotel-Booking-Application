import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hotels = controller.hotels;
    return AppScaffold(
      title: 'DreamStay',
      centerTitle: false,
      showBottomNavigation: true,
      bottomIndex: 0,
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You’re all caught up!')),
          ),
          icon: const Icon(Icons.notifications_none),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=85',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xD9001838)],
                ),
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Find Your Perfect Hotel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Book the best hotels around the world',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => Navigator.pushNamed(context, '/search'),
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: DreamStayColors.blue),
                          SizedBox(width: 8),
                          Text(
                            'Search hotels, cities...',
                            style: TextStyle(color: DreamStayColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeading(
            'Explore Categories',
            action: 'See All',
            onAction: () => Navigator.pushNamed(context, '/categories'),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _CategoryChip('Luxury', Icons.workspace_premium, Color(0xFFFFF3D9)),
                _CategoryChip('Budget', Icons.wallet, Color(0xFFE5F0FF)),
                _CategoryChip('Beach', Icons.beach_access, Color(0xFFE1F6EF)),
                _CategoryChip('City', Icons.location_city, Color(0xFFF0EAFE)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionHeading(
            'Popular Hotels',
            action: 'See All',
            onAction: () => Navigator.pushNamed(context, '/search'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 260,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hotels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, index) => HotelCard(hotel: hotels[index]),
            ),
          ),
          const SizedBox(height: 18),
          _WelcomeCard(name: controller.userName),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/categories');
        },
        child: Container(
          width: 82,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: DreamStayColors.blue, size: 28),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DreamStayColors.paleBlue,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.luggage, color: DreamStayColors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Ready for your next trip, $name?',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
}
