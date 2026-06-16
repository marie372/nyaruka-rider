class DriverModel {
  final String driverId;
  final String userId;
  final String fullName;
  final String phone;
  final String vehicleType;
  final String vehicleMake;
  final String vehicleModel;
  final String plateNumber;
  final double rating;
  final int totalTrips;
  final double? distanceM;
  final double? lng;
  final double? lat;
  final String status; // available | on_trip | offline

  const DriverModel({
    required this.driverId,
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.vehicleType,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.plateNumber,
    required this.rating,
    required this.totalTrips,
    this.distanceM,
    this.lng,
    this.lat,
    this.status = 'available',
  });

  factory DriverModel.fromJson(Map<String, dynamic> j) => DriverModel(
        driverId:     j['driver_id'] ?? j['id'],
        userId:       j['user_id'],
        fullName:     j['full_name'],
        phone:        j['phone'],
        vehicleType:  j['vehicle_type'],
        vehicleMake:  j['vehicle_make'],
        vehicleModel: j['vehicle_model'],
        plateNumber:  j['plate_number'],
        rating:       double.tryParse(j['rating'].toString()) ?? 5.0,
        totalTrips:   j['total_trips'] ?? 0,
        distanceM:    j['distance_m'] != null
            ? double.tryParse(j['distance_m'].toString())
            : null,
        lng:          j['lng'] != null
            ? double.tryParse(j['lng'].toString())
            : null,
        lat:          j['lat'] != null
            ? double.tryParse(j['lat'].toString())
            : null,
        status:       j['status'] ?? 'available',
      );

  // ETA estimate based on distance
  int get etaMinutes {
    if (distanceM == null) return 5;
    // Average 30 km/h in Kigali
    return ((distanceM! / 1000) / 30 * 60).ceil().clamp(1, 60);
  }

  String get vehicleLabel => '$vehicleMake $vehicleModel';
  String get distanceLabel {
    if (distanceM == null) return '';
    if (distanceM! < 1000) return '${distanceM!.toInt()}m away';
    return '${(distanceM! / 1000).toStringAsFixed(1)}km away';
  }
}