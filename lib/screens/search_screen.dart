import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _city = TextEditingController();
  String _category = 'All';
  double _maxPrice = 500;

  static const _filters = [
    'All',
    'Luxury',
    'Budget',
    'Beach',
    'City',
    'Family',
    'Business',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? 'All';
  }

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final query = _city.text.trim().toLowerCase();
    final results = controller.hotels.where((hotel) {
      final matchesCity =
          query.isEmpty ||
          hotel.city.toLowerCase().contains(query) ||
          hotel.name.toLowerCase().contains(query) ||
          hotel.country.toLowerCase().contains(query);
      final matchesCategory = switch (_category) {
        'All' => true,
        'Budget' => hotel.pricePerNight <= 100,
        'City' => hotel.category != 'Beach',
        _ => hotel.category.toLowerCase() == _category.toLowerCase(),
      };
      return matchesCity && matchesCategory && hotel.pricePerNight <= _maxPrice;
    }).toList();

    return AppScaffold(
      title: 'Search Hotels',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
        children: [
          TextField(
            controller: _city,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by city, hotel...',
              suffixIcon: _city.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _city.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 17),
          const Text('Dates', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => pickBookingDates(context, controller),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: DreamStayColors.border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: DreamStayColors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${formatDate(controller.checkIn)}  –  ${formatDate(controller.checkOut)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.edit_calendar_outlined, size: 19),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Text(
                'Guests',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                onPressed: controller.guests > 1
                    ? () => controller.setGuests(controller.guests - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${controller.guests} Guests'),
              IconButton(
                onPressed: controller.guests < 10
                    ? () => controller.setGuests(controller.guests + 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          Wrap(
            spacing: 7,
            runSpacing: 4,
            children: [
              for (final filter in _filters)
                ChoiceChip(
                  label: Text(filter),
                  selected: filter == _category,
                  onSelected: (_) => setState(() => _category = filter),
                  selectedColor: DreamStayColors.paleBlue,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Max price per night'),
              const Spacer(),
              Text(
                '\$${_maxPrice.round()}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          Slider(
            value: _maxPrice,
            min: 50,
            max: 500,
            divisions: 9,
            activeColor: DreamStayColors.blue,
            onChanged: (value) => setState(() => _maxPrice = value),
          ),
          const SizedBox(height: 4),
          SectionHeading('Hotels (${results.length})'),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No stays match these filters.\nTry another city or category.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: DreamStayColors.muted),
                ),
              ),
            )
          else
            for (final hotel in results) ...[
              const SizedBox(height: 10),
              HotelCard(hotel: hotel, horizontal: true),
            ],
        ],
      ),
    );
  }
}
