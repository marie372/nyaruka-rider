import 'package:go_router/go_router.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/booking/screens/destination_search_screen.dart';
import '../../features/booking/screens/ride_selection_screen.dart';
import '../../features/tracking/screens/driver_tracking_screen.dart';
import '../../features/trips/screens/trip_history_screen.dart';
import '../../features/payment/screens/payment_screen.dart';
import '../../features/wallet/screens/wallet_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/support/screens/support_screen.dart';
import '../../features/gifted_ride/screens/gifted_ride_screen.dart';
import '../../features/gifted_ride/screens/gifted_confirm_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';

abstract class AppRoutes {
  static const splash              = '/';
  static const login               = '/login';
  static const register            = '/register';
  static const home                = '/home';
  static const destinationSearch   = '/destination-search';
  static const rideSelection       = '/ride-selection';
  static const driverTracking      = '/driver-tracking';
  static const tripHistory         = '/trip-history';
  static const payment             = '/payment';
  static const wallet              = '/wallet';
  static const profile             = '/profile';
  static const support             = '/support';
  static const giftedRide          = '/gifted-ride';
  static const giftedConfirm       = '/gifted-confirm';
  static const chat                = '/chat';
  static const notifications       = '/notifications';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash,
        builder: (c, s) => const SplashScreen()),
    GoRoute(path: AppRoutes.login,
        builder: (c, s) => const LoginScreen()),
    GoRoute(path: AppRoutes.register,
        builder: (c, s) => const RegisterScreen()),
    GoRoute(path: AppRoutes.home,
        builder: (c, s) => const HomeScreen()),
    GoRoute(path: AppRoutes.destinationSearch,
        builder: (c, s) => const DestinationSearchScreen()),
    GoRoute(
      path: AppRoutes.rideSelection,
      builder: (c, s) {
        final extra = s.extra as Map<String, dynamic>?;
        return RideSelectionScreen(
          distanceKm: (extra?['distanceKm'] as double?) ?? 8.4,
          pickup: (extra?['pickup'] as String?) ?? 'Kigali City Center',
          destination: (extra?['destination'] as String?) ?? 'Destination',
        );
      },
    ),
    GoRoute(path: AppRoutes.driverTracking,
        builder: (c, s) => const DriverTrackingScreen()),
    GoRoute(path: AppRoutes.tripHistory,
        builder: (c, s) => const TripHistoryScreen()),
    GoRoute(path: AppRoutes.payment,
        builder: (c, s) => const PaymentScreen()),
    GoRoute(path: AppRoutes.wallet,
        builder: (c, s) => const WalletScreen()),
    GoRoute(path: AppRoutes.profile,
        builder: (c, s) => const ProfileScreen()),
    GoRoute(path: AppRoutes.support,
        builder: (c, s) => const SupportScreen()),
    GoRoute(path: AppRoutes.giftedRide,
        builder: (c, s) => const GiftedRideScreen()),
    GoRoute(path: AppRoutes.giftedConfirm,
        builder: (c, s) => const GiftedConfirmScreen()),
    GoRoute(path: AppRoutes.chat,
        builder: (c, s) => const ChatScreen()),
    GoRoute(path: AppRoutes.notifications,
        builder: (c, s) => const NotificationsScreen()),
  ],
);