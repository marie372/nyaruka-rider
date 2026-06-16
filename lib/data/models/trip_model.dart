class TripModel {
  final String id;
  final String clientId;
  final String? driverId;
  final String rideTypeSlug;
  final String rideTypeLabel;
  final String pickupAddress;
  final String destAddress;
  final double? pickupLat;
  final double? pickupLng;
  final double? destLat;
  final double? destLng;
  final double? distanceKm;
  final int? durationMin;
  final String? routePolyline;

  // Fare
  final int? baseFare;
  final int? distanceFare;
  final int? serviceFee;
  final double surgeMultiplier;
  final String? surgeLabel;
  final String? promoCode;
  final int discountAmount;
  final int? totalFare;

  // Status
  final String status;
  final DateTime requestedAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;

  // Gifted ride
  final bool isGifted;
  final String? giftedById;
  final String? beneficiaryId;

  // Driver info (joined)
  final String? driverName;
  final String? driverPhone;
  final double? driverRating;
  final String? vehicleMake;
  final String? vehicleModel;
  final String? plateNumber;

  // Rating
  final int? clientRating;

  const TripModel({
    required this.id,
    required this.clientId,
    this.driverId,
    required this.rideTypeSlug,
    required this.rideTypeLabel,
    required this.pickupAddress,
    required this.destAddress,
    this.pickupLat,
    this.pickupLng,
    this.destLat,
    this.destLng,
    this.distanceKm,
    this.durationMin,
    this.routePolyline,
    this.baseFare,
    this.distanceFare,
    this.serviceFee,
    this.surgeMultiplier = 1.0,
    this.surgeLabel,
    this.promoCode,
    this.discountAmount = 0,
    this.totalFare,
    required this.status,
    required this.requestedAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancelReason,
    this.isGifted = false,
    this.giftedById,
    this.beneficiaryId,
    this.driverName,
    this.driverPhone,
    this.driverRating,
    this.vehicleMake,
    this.vehicleModel,
    this.plateNumber,
    this.clientRating,
  });

  factory TripModel.fromJson(Map<String, dynamic> j) => TripModel(
        id:              j['id'],
        clientId:        j['client_id'],
        driverId:        j['driver_id'],
        rideTypeSlug:    j['ride_type_slug'] ?? '',
        rideTypeLabel:   j['ride_type_label'] ?? '',
        pickupAddress:   j['pickup_address'],
        destAddress:     j['dest_address'],
        distanceKm:      j['distance_km'] != null
            ? double.tryParse(j['distance_km'].toString())
            : null,
        durationMin:     j['duration_min'],
        routePolyline:   j['route_polyline'],
        baseFare:        j['base_fare'],
        distanceFare:    j['distance_fare'],
        serviceFee:      j['service_fee'],
        surgeMultiplier: double.tryParse(
                j['surge_multiplier']?.toString() ?? '1.0') ??
            1.0,
        surgeLabel:      j['surge_label'],
        promoCode:       j['promo_code'],
        discountAmount:  j['discount_amount'] ?? 0,
        totalFare:       j['total_fare'],
        status:          j['status'],
        requestedAt:     DateTime.parse(j['requested_at']),
        acceptedAt:      j['accepted_at'] != null
            ? DateTime.parse(j['accepted_at'])
            : null,
        startedAt:       j['started_at'] != null
            ? DateTime.parse(j['started_at'])
            : null,
        completedAt:     j['completed_at'] != null
            ? DateTime.parse(j['completed_at'])
            : null,
        cancelledAt:     j['cancelled_at'] != null
            ? DateTime.parse(j['cancelled_at'])
            : null,
        cancelReason:    j['cancel_reason'],
        isGifted:        j['is_gifted'] ?? false,
        giftedById:      j['gifted_by_id'],
        beneficiaryId:   j['beneficiary_id'],
        driverName:      j['driver_name'],
        driverPhone:     j['driver_phone'],
        driverRating:    j['driver_rating'] != null
            ? double.tryParse(j['driver_rating'].toString())
            : null,
        vehicleMake:     j['vehicle_make'],
        vehicleModel:    j['vehicle_model'],
        plateNumber:     j['plate_number'],
        clientRating:    j['client_rating'],
      );

  // Status helpers
  bool get isSearching     => status == 'searching';
  bool get isAccepted      => status == 'accepted';
  bool get isDriverArrived => status == 'driver_arrived';
  bool get isInProgress    => status == 'in_progress';
  bool get isCompleted     => status == 'completed';
  bool get isCancelled     => status == 'cancelled';
  bool get isActive        => ['searching', 'accepted', 'driver_arrived', 'in_progress'].contains(status);

  String get statusLabel {
    switch (status) {
      case 'searching':      return 'Finding driver...';
      case 'accepted':       return 'Driver on the way';
      case 'driver_arrived': return 'Driver arrived';
      case 'in_progress':    return 'Trip in progress';
      case 'completed':      return 'Completed';
      case 'cancelled':      return 'Cancelled';
      default:               return status;
    }
  }

  String get vehicleLabel =>
      (vehicleMake != null && vehicleModel != null)
          ? '$vehicleMake $vehicleModel'
          : '';
}