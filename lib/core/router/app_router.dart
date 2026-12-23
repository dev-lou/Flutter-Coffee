import 'package:go_router/go_router.dart';
import 'package:brew_and_co/screens/splash_screen.dart';
import 'package:brew_and_co/screens/auth_screen.dart';
import 'package:brew_and_co/screens/home_screen.dart';
import 'package:brew_and_co/screens/menu_screen.dart';
import 'package:brew_and_co/screens/order_screen.dart';
import 'package:brew_and_co/screens/tracking_screen.dart';
import 'package:brew_and_co/screens/order_history_screen.dart';
import 'package:brew_and_co/screens/loyalty_screen.dart';
import 'package:brew_and_co/screens/drink_detail_screen.dart';
import 'package:brew_and_co/models/drink_model.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/menu', builder: (context, state) => const MenuScreen()),
    GoRoute(path: '/order', builder: (context, state) => const OrderScreen()),
    GoRoute(
      path: '/tracking',
      builder: (context, state) => const TrackingScreen(),
    ),
    GoRoute(
      path: '/loyalty',
      builder: (context, state) => const LoyaltyScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const OrderHistoryScreen(),
    ),
    GoRoute(
      path: '/drink-detail',
      builder: (context, state) {
        final drink = state.extra as DrinkModel;
        return DrinkDetailScreen(drink: drink);
      },
    ),
  ],
);
