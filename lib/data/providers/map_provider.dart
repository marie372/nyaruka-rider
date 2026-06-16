import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../services/services.dart';

// ── Map state ─────────────────────────────────────────────
class MapState {
  final LatLng? userPosition;
  final LatLng? driverPosition;
  final LatLng? pickupPosition;
  final LatLng? destPosition;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final bool isLoadingLocation;
  final String? locationError;

  const MapState({
    this.userPosition,
    this.driverPosition,
    this.pickupPosition,
    this.destPosition,
    this.markers = const {},
    this.polylines = const {},
    this.isLoadingLocation = false,
    this.locationError,
  });

  MapState copyWith({
    LatLng? userPosition,
    LatLng? driverPosition,
    LatLng? pickupPosition,
    LatLng? destPosition,
    Set<Marker>? markers,
    Set<Polyline>? polylines,
    bool? isLoadingLocation,
    String? locationError,
    bool clearDriver = false,
    bool clearError = false,
  }) =>
      MapState(
        userPosition:      userPosition      ?? this.userPosition,
        driverPosition:    clearDriver ? null : driverPosition ?? this.driverPosition,
        pickupPosition:    pickupPosition    ?? this.pickupPosition,
        destPosition:      destPosition      ?? this.destPosition,
        markers:           markers           ?? this.markers,
        polylines:         polylines         ?? this.polylines,
        isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
        locationError:     clearError ? null : locationError ?? this.locationError,
      );
}

// ── Map notifier ──────────────────────────────────────────
class MapNotifier extends StateNotifier<MapState> {
  MapNotifier() : super(const MapState()) {
    _registerDriverLocationListener();
  }

  StreamSubscription<Position>? _locationSub;

  @override
  void dispose() {
    _locationSub?.cancel();
    super.dispose();
  }

  // Start watching user GPS
  Future<void> startLocationTracking() async {
    state = state.copyWith(isLoadingLocation: true);

    final position = await LocationService.getCurrentPosition();
    if (position == null) {
      state = state.copyWith(
        isLoadingLocation: false,
        locationError: 'Location permission denied',
      );
      return;
    }

    final latLng = LocationService.toLatLng(position);
    state = state.copyWith(
      userPosition:      latLng,
      isLoadingLocation: false,
    );
    _updateMarkers();

    // Stream continuous updates
    _locationSub = LocationService.getPositionStream().listen((pos) {
      final ll = LocationService.toLatLng(pos);
      state = state.copyWith(userPosition: ll);
      _updateMarkers();
    });
  }

  void stopLocationTracking() {
    _locationSub?.cancel();
    _locationSub = null;
  }

  // Set pickup & destination
  void setPickup(LatLng position, String address) {
    state = state.copyWith(pickupPosition: position);
    _updateMarkers();
  }

  void setDestination(LatLng position, String address) {
    state = state.copyWith(destPosition: position);
    _updateMarkers();
  }

  // Draw route polyline
  void drawRoute({
    required LatLng from,
    required LatLng to,
    required String encodedPolyline,
    bool isDriverToPickup = false,
  }) {
    final polylines = <Polyline>{
      Polyline(
        polylineId: PolylineId(isDriverToPickup ? 'driver_route' : 'trip_route'),
        points:     _decodePolyline(encodedPolyline),
        color:      isDriverToPickup
            ? const Color(0xFF3B82F6)  // blue — driver to pickup
            : const Color(0xFFF5A623), // gold — pickup to destination
        width:      5,
        patterns:   isDriverToPickup
            ? [PatternItem.dash(20), PatternItem.gap(10)]
            : [],
      ),
    };
    state = state.copyWith(polylines: polylines);
  }

  void clearPolylines() {
    state = state.copyWith(polylines: {});
  }

  // Listen for driver location from socket
  void _registerDriverLocationListener() {
    SocketService.onDriverLocationUpdate = (lng, lat) {
      final pos = LatLng(lat, lng);
      state = state.copyWith(driverPosition: pos);
      _updateMarkers();
    };
  }

  // Rebuild markers based on current state
  void _updateMarkers() {
    final markers = <Marker>{};

    if (state.userPosition != null) {
      markers.add(Marker(
        markerId:    const MarkerId('user'),
        position:    state.userPosition!,
        icon:        BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure),
        infoWindow:  const InfoWindow(title: 'You'),
      ));
    }

    if (state.pickupPosition != null) {
      markers.add(Marker(
        markerId:   const MarkerId('pickup'),
        position:   state.pickupPosition!,
        icon:       BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Pickup'),
      ));
    }

    if (state.destPosition != null) {
      markers.add(Marker(
        markerId:   const MarkerId('destination'),
        position:   state.destPosition!,
        icon:       BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(title: 'Destination'),
      ));
    }

    if (state.driverPosition != null) {
      markers.add(Marker(
        markerId:   const MarkerId('driver'),
        position:   state.driverPosition!,
        icon:       BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueYellow),
        infoWindow: const InfoWindow(title: 'Driver'),
      ));
    }

    state = state.copyWith(markers: markers);
  }

  // Decode Google Maps encoded polyline
  List<LatLng> _decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;
      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }
}

// ── Providers ─────────────────────────────────────────────
final mapProvider = StateNotifierProvider<MapNotifier, MapState>(
  (ref) => MapNotifier(),
);

final userPositionProvider = Provider<LatLng?>(
  (ref) => ref.watch(mapProvider).userPosition,
);

final driverPositionProvider = Provider<LatLng?>(
  (ref) => ref.watch(mapProvider).driverPosition,
);
DART
echo "map_provider done"