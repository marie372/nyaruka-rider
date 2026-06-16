/// Fare estimate returned from POST /api/trips/estimate
class RideEstimateModel {
  final String slug;
  final String rideTypeId;
  final int baseFare;
  final int distanceFare;
  final int serviceFee;
  final int surgeAmount;
  final double surgeMultiplier;
  final String? surgeLabel;
  final String? promoCode;
  final int discount;
  final int total;
  final double distanceKm;

  const RideEstimateModel({
    required this.slug,
    required this.rideTypeId,
    required this.baseFare,
    required this.distanceFare,
    required this.serviceFee,
    required this.surgeAmount,
    required this.surgeMultiplier,
    this.surgeLabel,
    this.promoCode,
    required this.discount,
    required this.total,
    required this.distanceKm,
  });

  factory RideEstimateModel.fromJson(Map<String, dynamic> j) =>
      RideEstimateModel(
        slug:            j['slug'],
        rideTypeId:      j['ride_type_id'] ?? '',
        baseFare:        j['base_fare'] ?? 0,
        distanceFare:    j['distance_fare'] ?? 0,
        serviceFee:      j['service_fee'] ?? 0,
        surgeAmount:     j['surge_amount'] ?? 0,
        surgeMultiplier: double.tryParse(
                j['surge_multiplier']?.toString() ?? '1.0') ??
            1.0,
        surgeLabel:      j['surge_label'],
        promoCode:       j['promo_code'],
        discount:        j['discount'] ?? 0,
        total:           j['total'] ?? 0,
        distanceKm:      double.tryParse(
                j['distance_km']?.toString() ?? '0') ??
            0,
      );

  String get totalFormatted {
    final s = total.toString();
    final buf = StringBuffer('RWF ');
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

/// Route info from Google Directions
class RouteModel {
  final double distanceKm;
  final int durationMin;
  final String polyline;
  final String startAddress;
  final String endAddress;

  const RouteModel({
    required this.distanceKm,
    required this.durationMin,
    required this.polyline,
    required this.startAddress,
    required this.endAddress,
  });

  factory RouteModel.fromJson(Map<String, dynamic> j) => RouteModel(
        distanceKm:   double.tryParse(j['distanceKm'].toString()) ?? 0,
        durationMin:  j['durationMin'] ?? 0,
        polyline:     j['polyline'] ?? '',
        startAddress: j['startAddress'] ?? '',
        endAddress:   j['endAddress'] ?? '',
      );
}