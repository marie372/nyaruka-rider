import '../models/models.dart';
import 'api_service.dart';

class TripService {

  // ── Estimate fares for all ride types ─────────────────
  static Future<ApiResponse<Map<String, dynamic>>> estimate({
    required double pickupLat,
    required double pickupLng,
    required double destLat,
    required double destLng,
    String? promoCode,
  }) async {
    final res = await ApiService.post('/trips/estimate', {
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'dest_lat':   destLat,
      'dest_lng':   destLng,
      if (promoCode != null) 'promo_code': promoCode,
    });
    if (!res.success) return ApiResponse.fail(res.error!);

    final route = RouteModel.fromJson(res.data!['route']);
    final estimates = (res.data!['estimates'] as List)
        .map((e) => RideEstimateModel.fromJson(e))
        .toList();

    return ApiResponse.ok({'route': route, 'estimates': estimates});
  }

  // ── Create a trip (normal ride) ───────────────────────
  static Future<ApiResponse<TripModel>> createTrip({
    required String rideTypeSlug,
    required double pickupLat,
    required double pickupLng,
    required String pickupAddress,
    required double destLat,
    required double destLng,
    required String destAddress,
    String? promoCode,
  }) async {
    final res = await ApiService.post('/trips', {
      'ride_type_slug':  rideTypeSlug,
      'pickup_lat':      pickupLat,
      'pickup_lng':      pickupLng,
      'pickup_address':  pickupAddress,
      'dest_lat':        destLat,
      'dest_lng':        destLng,
      'dest_address':    destAddress,
      if (promoCode != null) 'promo_code': promoCode,
    });
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(TripModel.fromJson(res.data!['trip']));
  }

  // ── Create a gifted trip ──────────────────────────────
  static Future<ApiResponse<TripModel>> createGiftedTrip({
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
    final res = await ApiService.post('/trips', {
      'ride_type_slug':  rideTypeSlug,
      'pickup_lat':      pickupLat,
      'pickup_lng':      pickupLng,
      'pickup_address':  pickupAddress,
      'dest_lat':        destLat,
      'dest_lng':        destLng,
      'dest_address':    destAddress,
      'is_gifted':       true,
      'beneficiary_id':  beneficiaryId,
      if (promoCode != null) 'promo_code': promoCode,
    });
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(TripModel.fromJson(res.data!['trip']));
  }

  // ── Get all trips for current user ────────────────────
  static Future<ApiResponse<List<TripModel>>> getTrips({
    String? status,
    int limit = 20,
    int offset = 0,
  }) async {
    var path = '/trips?limit=$limit&offset=$offset';
    if (status != null) path += '&status=$status';

    final res = await ApiService.getList(path);
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(
      res.data!.map((t) => TripModel.fromJson(t)).toList(),
    );
  }

  // ── Get a single trip ─────────────────────────────────
  static Future<ApiResponse<TripModel>> getTrip(String tripId) async {
    final res = await ApiService.get('/trips/$tripId');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(TripModel.fromJson(res.data!));
  }

  // ── Rate a trip ───────────────────────────────────────
  static Future<ApiResponse<String>> rateTrip({
    required String tripId,
    required int rating,
    String? review,
  }) async {
    final res = await ApiService.post('/trips/$tripId/rate', {
      'rating': rating,
      if (review != null) 'review': review,
    });
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(res.data!['message']);
  }

  // ── Find nearby drivers ───────────────────────────────
  static Future<ApiResponse<List<DriverModel>>> getNearbyDrivers({
    required double lat,
    required double lng,
    String? vehicleType,
    double radiusM = 5000,
  }) async {
    var path = '/drivers/nearby?lat=$lat&lng=$lng&radius=$radiusM';
    if (vehicleType != null) path += '&type=$vehicleType';

    final res = await ApiService.getList(path);
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(
      res.data!.map((d) => DriverModel.fromJson(d)).toList(),
    );
  }
}