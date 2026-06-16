import 'package:flutter/material.dart';

enum RideType { moto, ride, taxi, xl, delivery }

extension RideTypeExt on RideType {
  String get label {
    switch (this) {
      case RideType.moto:     return 'Moto';
      case RideType.ride:     return 'Ride';
      case RideType.taxi:     return 'Taxi';
      case RideType.xl:       return 'XL';
      case RideType.delivery: return 'Delivery';
    }
  }

  String get subtitle {
    switch (this) {
      case RideType.moto:     return '1 passenger';
      case RideType.ride:     return '4 passengers';
      case RideType.taxi:     return '4 passengers';
      case RideType.xl:       return '6 passengers';
      case RideType.delivery: return 'Package only';
    }
  }

  IconData get icon {
    switch (this) {
      case RideType.moto:     return Icons.electric_moped_rounded;
      case RideType.ride:     return Icons.directions_car_rounded;
      case RideType.taxi:     return Icons.local_taxi_rounded;
      case RideType.xl:       return Icons.airport_shuttle_rounded;
      case RideType.delivery: return Icons.inventory_2_rounded;
    }
  }

  int get etaMinutes {
    switch (this) {
      case RideType.moto:     return 2;
      case RideType.ride:     return 4;
      case RideType.taxi:     return 3;
      case RideType.xl:       return 7;
      case RideType.delivery: return 5;
    }
  }

  int get baseFare {
    switch (this) {
      case RideType.moto:     return 300;
      case RideType.ride:     return 500;
      case RideType.taxi:     return 800;
      case RideType.xl:       return 1000;
      case RideType.delivery: return 400;
    }
  }

  int get perKm {
    switch (this) {
      case RideType.moto:     return 200;
      case RideType.ride:     return 350;
      case RideType.taxi:     return 400;
      case RideType.xl:       return 500;
      case RideType.delivery: return 250;
    }
  }

  int get serviceFee {
    switch (this) {
      case RideType.moto:     return 100;
      case RideType.ride:     return 150;
      case RideType.taxi:     return 150;
      case RideType.xl:       return 200;
      case RideType.delivery: return 100;
    }
  }
}

class FareCalculator {
  static int calculate({
    required RideType type,
    required double distanceKm,
    DateTime? time,
  }) {
    final surge = _surge(time ?? DateTime.now());
    final raw = type.baseFare + (distanceKm * type.perKm).round() + type.serviceFee;
    return (raw * surge).round();
  }

  static FareBreakdown breakdown({
    required RideType type,
    required double distanceKm,
    String? promoCode,
    DateTime? time,
  }) {
    final now = time ?? DateTime.now();
    final surge = _surge(now);
    final surgeLabel = _surgeLabel(now);

    final base = type.baseFare;
    final distance = (distanceKm * type.perKm).round();
    final service = type.serviceFee;
    final surgeAmount = surge > 1.0 ? ((base + distance) * (surge - 1.0)).round() : 0;
    int subtotal = base + distance + service + surgeAmount;

    int discount = 0;
    if (promoCode?.toUpperCase() == 'NYARUKA20') {
      discount = (subtotal * 0.20).round();
    }

    return FareBreakdown(
      baseFare: base,
      distanceFare: distance,
      serviceFee: service,
      surgeAmount: surgeAmount,
      surgeLabel: surgeLabel,
      discount: discount,
      promoCode: promoCode,
      total: subtotal - discount,
      distanceKm: distanceKm,
    );
  }

  static double _surge(DateTime t) {
    final h = t.hour;
    if ((h >= 7 && h < 9) || (h >= 17 && h < 20)) return 1.5;
    if (h >= 22 || h < 5) return 1.3;
    return 1.0;
  }

  static String? _surgeLabel(DateTime t) {
    final h = t.hour;
    if ((h >= 7 && h < 9) || (h >= 17 && h < 20)) return 'Rush hour (×1.5)';
    if (h >= 22 || h < 5) return 'Night rate (×1.3)';
    return null;
  }

  static String formatRwf(int amount) {
    final s = amount.toString();
    final buf = StringBuffer('RWF ');
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class FareBreakdown {
  final int baseFare;
  final int distanceFare;
  final int serviceFee;
  final int surgeAmount;
  final String? surgeLabel;
  final int discount;
  final String? promoCode;
  final int total;
  final double distanceKm;

  const FareBreakdown({
    required this.baseFare,
    required this.distanceFare,
    required this.serviceFee,
    required this.surgeAmount,
    this.surgeLabel,
    required this.discount,
    this.promoCode,
    required this.total,
    required this.distanceKm,
  });
}