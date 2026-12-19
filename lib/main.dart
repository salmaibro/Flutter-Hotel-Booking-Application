import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/booking_details_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/hotel_details_screen.dart';
import 'screens/home_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/reservations_screen.dart';
import 'screens/room_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'services/app_controller.dart';
import 'widgets/app_scope.dart';
import 'widgets/dreamstay_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  await controller.initializeFirebase();
  runApp(DreamStayApp(controller: controller));
}

class DreamStayApp extends StatelessWidget {
  const DreamStayApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'DreamStay',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: DreamStayColors.blue,
            primary: DreamStayColors.blue,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: DreamStayColors.background,
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: DreamStayColors.ink,
            centerTitle: true,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: DreamStayColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: DreamStayColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: DreamStayColors.blue),
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegistrationScreen(),
          '/home': (_) => const HomeScreen(),
          '/categories': (_) => const CategoriesScreen(),
          '/search': (context) => SearchScreen(
                initialCategory:
                    ModalRoute.of(context)?.settings.arguments as String?,
              ),
          '/hotel': (_) => const HotelDetailsScreen(),
          '/room': (_) => const RoomDetailsScreen(),
          '/booking': (_) => const BookingDetailsScreen(),
          '/payment': (_) => const PaymentScreen(),
          '/reservations': (_) => const ReservationsScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }
}
