import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../services/app_controller.dart';
import 'app_scope.dart';

class DreamStayColors {
  static const blue = Color(0xFF0D4DB8);
  static const darkBlue = Color(0xFF073985);
  static const ink = Color(0xFF17233C);
  static const muted = Color(0xFF758198);
  static const background = Color(0xFFF5F7FB);
  static const border = Color(0xFFE5EAF2);
  static const paleBlue = Color(0xFFEAF1FF);
  static const green = Color(0xFF168354);
}

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showBottomNavigation = false,
    this.bottomIndex = 0,
    this.actions,
    this.leading,
    this.centerTitle = true,
  });

  final String title;
  final Widget body;
  final bool showBottomNavigation;
  final int bottomIndex;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: centerTitle,
        leading: leading,
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (controller.notice != null)
              AppNoticeBanner(message: controller.notice!),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 760) return body;
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: body,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: showBottomNavigation
          ? DreamStayBottomNav(selectedIndex: bottomIndex)
          : null,
    );
  }
}

class AppNoticeBanner extends StatelessWidget {
  const AppNoticeBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    color: const Color(0xFFFFF3D6),
    child: Row(
      children: [
        const Icon(Icons.info_outline, size: 17, color: Color(0xFF805600)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(fontSize: 11, color: Color(0xFF684700)),
          ),
        ),
      ],
    ),
  );
}

class DreamStayBottomNav extends StatelessWidget {
  const DreamStayBottomNav({super.key, required this.selectedIndex});

  final int selectedIndex;

  static const _routes = ['/home', '/search', '/reservations', '/profile'];
  static const _items = [
    (Icons.home_outlined, Icons.home, 'Home'),
    (Icons.search, Icons.search, 'Search'),
    (Icons.bookmark_border, Icons.bookmark, 'Bookings'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: (index) {
      if (index != selectedIndex) {
        Navigator.pushReplacementNamed(context, _routes[index]);
      }
    },
    destinations: [
      for (final item in _items)
        NavigationDestination(
          icon: Icon(item.$1),
          selectedIcon: Icon(item.$2),
          label: item.$3,
        ),
    ],
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      style: FilledButton.styleFrom(
        backgroundColor: DreamStayColors.blue,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: DreamStayColors.ink,
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            action!,
            style: const TextStyle(
              color: DreamStayColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ],
  );
}

class HotelImage extends StatefulWidget {
  const HotelImage({
    super.key,
    required this.hotel,
    this.room = false,
    this.roomOption,
    this.height,
    this.width,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });

  final Hotel hotel;
  final bool room;
  final HotelRoom? roomOption;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;

  @override
  State<HotelImage> createState() => _HotelImageState();
}

class _HotelImageState extends State<HotelImage> {
  Future<String>? _storageUrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadStorageImage();
  }

  @override
  void didUpdateWidget(covariant HotelImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hotel.id != widget.hotel.id ||
        oldWidget.room != widget.room ||
        oldWidget.roomOption?.id != widget.roomOption?.id) {
      _loadStorageImage();
    }
  }

  void _loadStorageImage() {
    final controller = AppScope.of(context);
    final path = widget.room
        ? widget.roomOption?.storagePath ?? widget.hotel.roomStoragePath
        : widget.hotel.storagePath;
    _storageUrl = controller.firebaseReady && path != null
        ? FirebaseStorage.instance.ref(path).getDownloadURL()
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final fallback = widget.room
        ? widget.roomOption?.imageUrl ?? widget.hotel.roomImageUrl
        : widget.hotel.imageUrl;
    final radius = BorderRadius.circular(widget.borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: _storageUrl == null
          ? _networkImage(fallback)
          : FutureBuilder<String>(
              future: _storageUrl,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      _networkImage(fallback),
                      Positioned(
                        top: 5,
                        right: 5,
                        child: Tooltip(
                          message:
                              'Firebase Storage image unavailable: '
                              '${snapshot.error}',
                          child: const CircleAvatar(
                            radius: 13,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.deepOrange,
                              size: 17,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                if (!snapshot.hasData) {
                  return const ColoredBox(
                    color: DreamStayColors.paleBlue,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                return _networkImage(snapshot.data!);
              },
            ),
    );
  }

  Widget _networkImage(String url) => Image.network(
    url,
    height: widget.height,
    width: widget.width,
    fit: widget.fit,
    errorBuilder: (context, error, stackTrace) => Container(
      height: widget.height,
      width: widget.width,
      color: DreamStayColors.paleBlue,
      alignment: Alignment.center,
      child: const Icon(Icons.hotel, size: 42, color: DreamStayColors.blue),
    ),
    loadingBuilder: (context, child, progress) {
      if (progress == null) return child;
      return Container(
        height: widget.height,
        width: widget.width,
        color: DreamStayColors.paleBlue,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    },
  );
}

class HotelCard extends StatelessWidget {
  const HotelCard({
    super.key,
    required this.hotel,
    this.horizontal = false,
    this.showFavorite = true,
  });

  final Hotel hotel;
  final bool horizontal;
  final bool showFavorite;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        controller.selectHotel(hotel);
        Navigator.pushNamed(context, '/hotel');
      },
      child: Container(
        width: horizontal ? null : 250,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B15284A),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: horizontal
            ? Row(
                children: [
                  _image(context),
                  const SizedBox(width: 12),
                  Expanded(child: _details(context)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _image(context),
                  const SizedBox(height: 10),
                  _details(context),
                ],
              ),
      ),
    );
  }

  Widget _image(BuildContext context) {
    final controller = AppScope.of(context);
    final width = horizontal ? 112.0 : double.infinity;
    return Stack(
      children: [
        HotelImage(
          hotel: hotel,
          height: horizontal ? 112 : 145,
          width: width,
          borderRadius: 13,
        ),
        if (showFavorite)
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.white.withValues(alpha: .94),
              shape: const CircleBorder(),
              child: IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.toggleFavorite(hotel),
                icon: Icon(
                  controller.isFavorite(hotel)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  size: 19,
                  color: controller.isFavorite(hotel)
                      ? Colors.redAccent
                      : DreamStayColors.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _details(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        hotel.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: DreamStayColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
      const SizedBox(height: 4),
      Row(
        children: [
          const Icon(Icons.location_on, size: 14, color: DreamStayColors.blue),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              '${hotel.city}, ${hotel.country}',
              style: const TextStyle(
                color: DreamStayColors.muted,
                fontSize: 12,
              ),
              maxLines: 1,
            ),
          ),
          const Icon(Icons.star, color: Color(0xFFFFB928), size: 15),
          Text(
            hotel.rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      const SizedBox(height: 7),
      RichText(
        text: TextSpan(
          style: const TextStyle(color: DreamStayColors.ink),
          children: [
            TextSpan(
              text: '\$${hotel.pricePerNight}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const TextSpan(
              text: ' / night',
              style: TextStyle(color: DreamStayColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
}

String formatDate(DateTime date) =>
    '${_month(date.month)} ${date.day}, ${date.year}';

String formatDateRange(DateTime start, DateTime end) =>
    '${_shortMonth(start.month)} ${start.day} – ${_shortMonth(end.month)} ${end.day}';

String _month(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];

String _shortMonth(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][month - 1];

Future<void> pickBookingDates(
  BuildContext context,
  AppController controller,
) async {
  final now = DateTime.now();
  final dates = await showDateRangePicker(
    context: context,
    firstDate: now,
    lastDate: now.add(const Duration(days: 730)),
    initialDateRange: DateTimeRange(
      start: controller.checkIn.isBefore(now) ? now : controller.checkIn,
      end:
          controller.checkOut.isBefore(now) ||
              !controller.checkOut.isAfter(controller.checkIn)
          ? now.add(const Duration(days: 1))
          : controller.checkOut,
    ),
  );
  if (dates != null) controller.setDates(dates.start, dates.end);
}

void showAppError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(error.toString()),
        behavior: SnackBarBehavior.floating,
      ),
    );
}
