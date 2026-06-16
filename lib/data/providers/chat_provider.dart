import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

// ── Trip state ────────────────────────────────────────────
enum TripPhase { idle, searching, accepted, driverArrived, inProgress, completed, cancelled }

class TripState {
  final TripModel? currentTrip;
  final TripPhase phase;
  final List<TripModel> history;
  final List<RideEstimateModel> estimates;
  final RouteModel? route;
  final bool isLoading;
  final String? error;

  const TripState({
    this.currentTrip,
    this.phase = TripPhase.idle,
    this.history = const [],
    this.estimates = const [],
    this.route,
    this.isLoading = false,
    this.error,
  });

  TripState copyWith({
    TripModel? currentTrip,
    TripPhase? phase,
    List<TripModel>? history,
    List<RideEstimateModel>? estimates,
    RouteModel? route,
    bool? isLoading,
    String? error,
    bool clearTrip = false,
    bool clearError = false,
    bool clearRoute = false,
  }) =>
      TripState(
        currentTrip: clearTrip ? null : currentTrip ?? this.currentTrip,
        phase:       phase     ?? this.phase,
        history:     history   ?? this.history,
        estimates:   estimates ?? this.estimates,
        route:       clearRoute ? null : route ?? this.route,
        isLoading:   isLoading ?? this.isLoading,
        error:       clearError ? null : error ?? this.error,
      );
}

// ── Trip notifier ─────────────────────────────────────────
class TripNotifier extends StateNotifier<TripState> {
  TripNotifier() : super(const TripState()) {
    _registerSocketListeners();
  }

  void _registerSocketListeners() {
    // Driver accepted
    SocketService.onTripAccepted = (trip) {
      state = state.copyWith(
        currentTrip: trip,
        phase: TripPhase.accepted,
      );
      SocketService.subscribeToTrip(trip.id);
    };

    // Driver arrived at pickup
    SocketService.onDriverArrived = (_) {
      state = state.copyWith(phase: TripPhase.driverArrived);
    };

    // Trip started
    SocketService.onTripStarted = (_) {
      state = state.copyWith(phase: TripPhase.inProgress);
    };

    // Trip completed
    SocketService.onTripCompleted = (_) {
      state = state.copyWith(phase: TripPhase.completed);
    };

    // Trip cancelled
    SocketService.onTripCancelled = (_, __) {
      state = state.copyWith(
        phase: TripPhase.cancelled,
        clearTrip: true,
      );
    };
  }

  // Fetch fare estimates
  Future<bool> fetchEstimates({
    required double pickupLat,
    required double pickupLng,
    required double destLat,
    required double destLng,
    String? promoCode,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final res = await TripService.estimate(
      pickupLat:  pickupLat,
      pickupLng:  pickupLng,
      destLat:    destLat,
      destLng:    destLng,
      promoCode:  promoCode,
    );
    if (res.success) {
      state = state.copyWith(
        isLoading: false,
        route:     res.data!['route'] as RouteModel,
        estimates: res.data!['estimates'] as List<RideEstimateModel>,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  // Create normal trip
  Future<bool> createTrip({
    required String rideTypeSlug,
    required double pickupLat,
    required double pickupLng,
    required String pickupAddress,
    required double destLat,
    required double destLng,
    required String destAddress,
    String? promoCode,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final res = await TripService.createTrip(
      rideTypeSlug:  rideTypeSlug,
      pickupLat:     pickupLat,
      pickupLng:     pickupLng,
      pickupAddress: pickupAddress,
      destLat:       destLat,
      destLng:       destLng,
      destAddress:   destAddress,
      promoCode:     promoCode,
    );
    if (res.success) {
      state = state.copyWith(
        isLoading:   false,
        currentTrip: res.data,
        phase:       TripPhase.searching,
      );
      SocketService.subscribeToTrip(res.data!.id);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  // Create gifted trip
  Future<bool> createGiftedTrip({
    required String rideTypeSlug,
    required double pickupLat,
    required double pickupLng,
    required String pickupAddress,
    required double destLat,
    required double destLng,
    required String destAddress,
    required String beneficiaryId,
    String? promoCode,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final res = await TripService.createGiftedTrip(
      rideTypeSlug:  rideTypeSlug,
      pickupLat:     pickupLat,
      pickupLng:     pickupLng,
      pickupAddress: pickupAddress,
      destLat:       destLat,
      destLng:       destLng,
      destAddress:   destAddress,
      beneficiaryId: beneficiaryId,
      promoCode:     promoCode,
    );
    if (res.success) {
      state = state.copyWith(isLoading: false, phase: TripPhase.searching);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  // Load trip history
  Future<void> loadHistory({String? status}) async {
    state = state.copyWith(isLoading: true);
    final res = await TripService.getTrips(status: status);
    if (res.success) {
      state = state.copyWith(isLoading: false, history: res.data);
    } else {
      state = state.copyWith(isLoading: false, error: res.error);
    }
  }

  // Rate completed trip
  Future<bool> rateTrip({
    required String tripId,
    required int rating,
    String? review,
  }) async {
    final res = await TripService.rateTrip(
      tripId: tripId,
      rating: rating,
      review: review,
    );
    return res.success;
  }

  // Cancel current trip
  void cancelTrip({String? reason}) {
    if (state.currentTrip != null) {
      SocketService.cancelTrip(state.currentTrip!.id, reason: reason);
    }
    state = state.copyWith(
      phase:      TripPhase.idle,
      clearTrip:  true,
      clearRoute: true,
    );
  }

  // Reset after completed/cancelled
  void resetTrip() {
    state = state.copyWith(
      phase:      TripPhase.idle,
      clearTrip:  true,
      clearRoute: true,
      clearError: true,
    );
  }

  void clearError() => state = state.copyWith(clearError: true);
}

// ── Providers ─────────────────────────────────────────────
final tripProvider = StateNotifierProvider<TripNotifier, TripState>(
  (ref) => TripNotifier(),
);

final currentTripProvider = Provider<TripModel?>(
  (ref) => ref.watch(tripProvider).currentTrip,
);

final tripPhaseProvider = Provider<TripPhase>(
  (ref) => ref.watch(tripProvider).phase,
);

final estimatesProvider = Provider<List<RideEstimateModel>>(
  (ref) => ref.watch(tripProvider).estimates,
);

final tripHistoryProvider = Provider<List<TripModel>>(
  (ref) => ref.watch(tripProvider).history,
);
DART
echo "trip_provider done"