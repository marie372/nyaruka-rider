import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/fare_calculator.dart';
import '../../../shared/widgets/nyaruka_button.dart';

// ── Trip phase ────────────────────────────────────────────
enum TripPhase {
  searching,      // looking for driver
  driverAccepted, // driver heading to pickup
  driverArrived,  // driver at pickup
  inProgress,     // pickup → destination
  completed,      // trip done
}

class DriverTrackingScreen extends StatefulWidget {
  final RideType rideType;
  final int fare;
  final String pickup;
  final String destination;
  final double distanceKm;

  const DriverTrackingScreen({
    super.key,
    this.rideType = RideType.moto,
    this.fare = 1408,
    this.pickup = 'Kigali City Center, Rwanda',
    this.destination = 'Kimironko Market',
    this.distanceKm = 8.4,
  });

  @override
  State<DriverTrackingScreen> createState() => _DriverTrackingScreenState();
}

class _DriverTrackingScreenState extends State<DriverTrackingScreen>
    with TickerProviderStateMixin {
  // Map
  GoogleMapController? _mapController;
  static const _kigali = LatLng(-1.9441, 30.0619);
  static const _pickup = LatLng(-1.9441, 30.0619);
  static const _destination = LatLng(-1.9355, 30.1035);

  // Mock driver start position (nearby)
  LatLng _driverPosition = const LatLng(-1.9510, 30.0580);

  // State
  TripPhase _phase = TripPhase.searching;
  int _etaSeconds = 180; // 3 min
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  bool _chatOpen = false;

  // Timers & animations
  Timer? _searchTimer;
  Timer? _etaTimer;
  Timer? _driverMoveTimer;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  // Chat
  final List<_ChatMessage> _messages = [
    _ChatMessage(text: 'Ndaza vuba!', isDriver: true, time: '10:22'),
  ];
  final _chatController = TextEditingController();
  final _chatScrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();

    // Pulse for searching state
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    // Slide for bottom card
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));

    _buildMarkers();
    _startSearching();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _etaTimer?.cancel();
    _driverMoveTimer?.cancel();
    _pulseCtrl.dispose();
    _slideCtrl.dispose();
    _mapController?.dispose();
    _chatController.dispose();
    _chatScrollCtrl.dispose();
    super.dispose();
  }

  // ── Simulate driver matching (2s) ─────────────────────
  void _startSearching() {
    _searchTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _phase = TripPhase.driverAccepted);
      _buildMarkers();
      _buildPolylines(toPickup: true);
      _startDriverMovement();
      _startEtaCountdown();
      _animateCameraToRoute();
    });
  }

  // ── ETA countdown ──────────────────────────────────────
  void _startEtaCountdown() {
    _etaTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_etaSeconds > 0) _etaSeconds--;
      });
      // Driver arrives when ETA hits 0
      if (_etaSeconds <= 0 && _phase == TripPhase.driverAccepted) {
        _etaTimer?.cancel();
        _onDriverArrived();
      }
    });
  }

  // ── Simulate driver movement toward pickup ─────────────
  void _startDriverMovement() {
    _driverMoveTimer =
        Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (!mounted || _phase != TripPhase.driverAccepted) return;
      setState(() {
        // Interpolate driver toward pickup
        final lat = _driverPosition.latitude +
            (_pickup.latitude - _driverPosition.latitude) * 0.08;
        final lng = _driverPosition.longitude +
            (_pickup.longitude - _driverPosition.longitude) * 0.08;
        _driverPosition = LatLng(lat, lng);
      });
      _buildMarkers();
    });
  }

  void _onDriverArrived() {
    _driverMoveTimer?.cancel();
    setState(() {
      _phase = TripPhase.driverArrived;
      _driverPosition = _pickup;
    });
    _buildMarkers();
    _showArrivalSnackbar();
  }

  void _onStartTrip() {
    setState(() {
      _phase = TripPhase.inProgress;
      _etaSeconds = (widget.distanceKm * 3 * 60 ~/ 1).toInt();
    });
    _buildPolylines(toPickup: false);
    _animateCameraToRoute();
    _startEtaCountdown();
    // Simulate driver moving to destination
    _driverMoveTimer =
        Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (!mounted || _phase != TripPhase.inProgress) return;
      setState(() {
        final lat = _driverPosition.latitude +
            (_destination.latitude - _driverPosition.latitude) * 0.05;
        final lng = _driverPosition.longitude +
            (_destination.longitude - _driverPosition.longitude) * 0.05;
        _driverPosition = LatLng(lat, lng);
      });
      _buildMarkers();
    });
  }

  void _onTripCompleted() {
    _driverMoveTimer?.cancel();
    _etaTimer?.cancel();
    setState(() => _phase = TripPhase.completed);
    _showCompletedDialog();
  }

  // ── Map helpers ────────────────────────────────────────
  void _buildMarkers() {
    _markers = {
      // Pickup
      Marker(
        markerId: MarkerId('pickup'),
        position: _pickup,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
      // Destination
      Marker(
        markerId: MarkerId('destination'),
        position: _destination,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
      // Driver
      Marker(
        markerId: const MarkerId('driver'),
        position: _driverPosition,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        infoWindow: const InfoWindow(title: 'Jean-Pierre'),
      ),
    };
  }

  void _buildPolylines({required bool toPickup}) {
    if (toPickup) {
      // Driver → Pickup (blue)
      _polylines = {
        Polyline(
          polylineId: const PolylineId('driver_to_pickup'),
          points: [_driverPosition, _pickup],
          color: AppColors.info,
          width: 4,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      };
    } else {
      // Pickup → Destination (gold)
      _polylines = {
        Polyline(
          polylineId: const PolylineId('trip_route'),
          points: [_pickup, _destination],
          color: AppColors.primary,
          width: 5,
        ),
      };
    }
  }

  void _animateCameraToRoute() {
    final points = _phase == TripPhase.inProgress
        ? [_pickup, _destination]
        : [_driverPosition, _pickup];

    final minLat = points.map((p) => p.latitude).reduce(math.min);
    final maxLat = points.map((p) => p.latitude).reduce(math.max);
    final minLng = points.map((p) => p.longitude).reduce(math.min);
    final maxLng = points.map((p) => p.longitude).reduce(math.max);

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.01, minLng - 0.01),
          northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
        ),
        80,
      ),
    );
  }

  void _showArrivalSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.location_on_rounded,
                color: AppColors.primary, size: 18),
            const SizedBox(width: AppSizes.sm),
            Text('Driver has arrived at your pickup!',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textPrimary)),
          ],
        ),
        backgroundColor: AppColors.bgCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TripCompletedDialog(
        fare: widget.fare,
        destination: widget.destination,
        onDone: () {
          Navigator.pop(context);
          context.go(AppRoutes.home);
        },
        onViewHistory: () {
          Navigator.pop(context);
          context.go(AppRoutes.tripHistory);
        },
      ),
    );
  }

  // ── Chat helpers ───────────────────────────────────────
  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(
        text: text,
        isDriver: false,
        time:
            '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      ));
    });
    _chatController.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      _chatScrollCtrl.animateTo(
        _chatScrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  String get _etaFormatted {
    final m = _etaSeconds ~/ 60;
    final s = _etaSeconds % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // ── Full screen map ────────────────────────────
          GoogleMap(
            onMapCreated: (c) {
              _mapController = c;
              c.setMapStyle(_darkMapStyle);
            },
            initialCameraPosition: const CameraPosition(
              target: _kigali,
              zoom: 14,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),

          // ── Top overlay bar ────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.lg,
                vertical: AppSizes.sm,
              ),
              child: Row(
                children: [
                  _MapIconBtn(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => _showCancelDialog(),
                  ),
                  const Spacer(),
                  if (_phase == TripPhase.driverAccepted ||
                      _phase == TripPhase.inProgress)
                    _EtaChip(
                      label: _phase == TripPhase.inProgress
                          ? 'ETA to destination'
                          : 'Driver arriving',
                      eta: _etaFormatted,
                    ),
                  const Spacer(),
                  _MapIconBtn(
                    icon: Icons.my_location_rounded,
                    onTap: () => _mapController?.animateCamera(
                      CameraUpdate.newLatLng(_pickup),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Phase: Searching ───────────────────────────
          if (_phase == TripPhase.searching)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: _SearchingCard(pulseAnim: _pulseAnim),
            ),

          // ── Phase: Driver accepted / arrived / in progress ──
          if (_phase != TripPhase.searching &&
              _phase != TripPhase.completed &&
              !_chatOpen)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: SlideTransition(
                position: _slideAnim,
                child: _DriverCard(
                  phase: _phase,
                  etaFormatted: _etaFormatted,
                  rideType: widget.rideType,
                  onChat: () => setState(() => _chatOpen = true),
                  onStartTrip: _phase == TripPhase.driverArrived
                      ? _onStartTrip
                      : null,
                  onEndTrip: _phase == TripPhase.inProgress
                      ? _onTripCompleted
                      : null,
                  onCancel: _showCancelDialog,
                ),
              ),
            ),

          // ── Chat overlay ───────────────────────────────
          if (_chatOpen)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: _ChatPanel(
                messages: _messages,
                controller: _chatController,
                scrollController: _chatScrollCtrl,
                onSend: _sendMessage,
                onClose: () => setState(() => _chatOpen = false),
              ),
            ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: Text('Cancel ride?', style: AppTextStyles.h3),
        content: Text(
          'Are you sure you want to cancel this ride?',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('No, keep it',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.primary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go(AppRoutes.home);
            },
            child: Text('Yes, cancel',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ── Searching card ─────────────────────────────────────────
class _SearchingCard extends StatelessWidget {
  final Animation<double> pulseAnim;
  const _SearchingCard({required this.pulseAnim});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusXl)),
      ),
      padding: const EdgeInsets.all(AppSizes.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: pulseAnim,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.15),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.4), width: 2),
              ),
              child: const Icon(Icons.search_rounded,
                  color: AppColors.primary, size: 32),
            ),
          ),
          const SizedBox(height: AppSizes.lg),
          Text('Finding your driver...', style: AppTextStyles.h3),
          const SizedBox(height: AppSizes.sm),
          Text(
            'Searching for available drivers nearby',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.xl),
          const LinearProgressIndicator(
            backgroundColor: AppColors.border,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// ── ETA chip ──────────────────────────────────────────────
class _EtaChip extends StatelessWidget {
  final String label;
  final String eta;
  const _EtaChip({required this.label, required this.eta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: AppSizes.sm),
      decoration: BoxDecoration(
        color: AppColors.bgCard.withOpacity(0.95),
        borderRadius: BorderRadius.circular(AppSizes.radiusRound),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: AppColors.success, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSizes.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary)),
              Text(eta,
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Driver card ───────────────────────────────────────────
class _DriverCard extends StatelessWidget {
  final TripPhase phase;
  final String etaFormatted;
  final RideType rideType;
  final VoidCallback onChat;
  final VoidCallback? onStartTrip;
  final VoidCallback? onEndTrip;
  final VoidCallback onCancel;

  const _DriverCard({
    required this.phase,
    required this.etaFormatted,
    required this.rideType,
    required this.onChat,
    this.onStartTrip,
    this.onEndTrip,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 20, offset: Offset(0, -4))
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.md,
        AppSizes.lg,
        AppSizes.md + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.bgCardLight,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // Phase label
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md, vertical: 6),
            decoration: BoxDecoration(
              color: _phaseColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSizes.radiusRound),
              border: Border.all(color: _phaseColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                        color: _phaseColor, shape: BoxShape.circle)),
                const SizedBox(width: AppSizes.sm),
                Text(_phaseLabel,
                    style: AppTextStyles.caption.copyWith(
                        color: _phaseColor, fontWeight: FontWeight.w600)),
              ],
            ),
          ),

          const SizedBox(height: AppSizes.md),

          // Driver info row
          Row(
            children: [
              // Avatar
              Container(
                width: AppSizes.avatarMd,
                height: AppSizes.avatarMd,
                decoration: BoxDecoration(
                  color: AppColors.bgCardLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.3), width: 2),
                ),
                child: const Center(
                    child: Text('👨🏾', style: TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: AppSizes.md),

              // Name + rating + car
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jean-Pierre Habimana',
                        style: AppTextStyles.h3),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.primary, size: 14),
                        const SizedBox(width: 2),
                        Text('4.8 · 120 trips',
                            style: AppTextStyles.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text('Toyota Corolla',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textPrimary)),
                        const SizedBox(width: AppSizes.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.bgDark,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusSm),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text('RAB 4521E',
                              style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ETA badge
              if (phase == TripPhase.driverAccepted)
                Container(
                  padding: const EdgeInsets.all(AppSizes.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: Column(
                    children: [
                      Text(etaFormatted.split(' ').first,
                          style: AppTextStyles.h3
                              .copyWith(color: AppColors.bgDark)),
                      Text('away',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.bgDark)),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSizes.lg),

          // Action buttons (improved hierarchy from mockup)
          Row(
            children: [
              // Chat (primary when driver accepted)
              Expanded(
                child: GestureDetector(
                  onTap: onChat,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded,
                            color: AppColors.primary, size: AppSizes.iconMd),
                        const SizedBox(width: AppSizes.xs),
                        Text('Chat',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm),

              // Start Trip / End Trip (phase-dependent)
              if (onStartTrip != null)
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: onStartTrip,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.15),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                            color: AppColors.success.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.play_arrow_rounded,
                              color: AppColors.success,
                              size: AppSizes.iconMd),
                          const SizedBox(width: AppSizes.xs),
                          Text('Start Trip',
                              style: AppTextStyles.labelLarge
                                  .copyWith(color: AppColors.success)),
                        ],
                      ),
                    ),
                  ),
                )
              else if (onEndTrip != null)
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: onEndTrip,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.flag_rounded,
                              color: AppColors.bgDark,
                              size: AppSizes.iconMd),
                          const SizedBox(width: AppSizes.xs),
                          Text('End Trip',
                              style: AppTextStyles.labelLarge
                                  .copyWith(color: AppColors.bgDark)),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.route_rounded,
                            color: AppColors.textSecondary,
                            size: AppSizes.iconMd),
                        const SizedBox(width: AppSizes.xs),
                        Text('On the way',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),

              const SizedBox(width: AppSizes.sm),

              // Cancel (danger — small, tucked right)
              GestureDetector(
                onTap: onCancel,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                        color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: AppColors.error, size: AppSizes.iconMd),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color get _phaseColor {
    switch (phase) {
      case TripPhase.driverAccepted: return AppColors.info;
      case TripPhase.driverArrived: return AppColors.success;
      case TripPhase.inProgress: return AppColors.primary;
      default: return AppColors.textSecondary;
    }
  }

  String get _phaseLabel {
    switch (phase) {
      case TripPhase.driverAccepted: return 'Driver is on the way';
      case TripPhase.driverArrived: return 'Driver has arrived';
      case TripPhase.inProgress: return 'Trip in progress';
      default: return '';
    }
  }
}

// ── Chat panel ────────────────────────────────────────────
class _ChatPanel extends StatelessWidget {
  final List<_ChatMessage> messages;
  final TextEditingController controller;
  final ScrollController scrollController;
  final VoidCallback onSend;
  final VoidCallback onClose;

  const _ChatPanel({
    required this.messages,
    required this.controller,
    required this.scrollController,
    required this.onSend,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
        boxShadow: [
          BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, -4))
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.lg, AppSizes.md, AppSizes.sm, AppSizes.sm),
            child: Row(
              children: [
                Text('Chat with Driver', style: AppTextStyles.h3),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(AppSizes.md),
              itemCount: messages.length,
              itemBuilder: (_, i) => _MessageBubble(msg: messages[i]),
            ),
          ),

          // Input
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSizes.md,
              AppSizes.sm,
              AppSizes.sm,
              AppSizes.sm + MediaQuery.of(context).padding.bottom,
            ),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                      filled: true,
                      fillColor: AppColors.bgDark,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusRound),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.md, vertical: AppSizes.sm),
                      isDense: true,
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                GestureDetector(
                  onTap: onSend,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: AppColors.bgDark, size: AppSizes.iconMd),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Message bubble ────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final _ChatMessage msg;
  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment:
          msg.isDriver ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: AppSizes.sm),
        decoration: BoxDecoration(
          color: msg.isDriver ? AppColors.bgCardLight : AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppSizes.radiusLg),
            topRight: const Radius.circular(AppSizes.radiusLg),
            bottomLeft: Radius.circular(
                msg.isDriver ? AppSizes.xs : AppSizes.radiusLg),
            bottomRight: Radius.circular(
                msg.isDriver ? AppSizes.radiusLg : AppSizes.xs),
          ),
        ),
        child: Column(
          crossAxisAlignment: msg.isDriver
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Text(
              msg.text,
              style: AppTextStyles.bodyMedium.copyWith(
                color:
                    msg.isDriver ? AppColors.textPrimary : AppColors.bgDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              msg.time,
              style: AppTextStyles.caption.copyWith(
                color: msg.isDriver
                    ? AppColors.textSecondary
                    : AppColors.bgDark.withOpacity(0.6),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Trip completed dialog ─────────────────────────────────
class _TripCompletedDialog extends StatelessWidget {
  final int fare;
  final String destination;
  final VoidCallback onDone;
  final VoidCallback onViewHistory;

  const _TripCompletedDialog({
    required this.fare,
    required this.destination,
    required this.onDone,
    required this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgCard,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXl)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.success.withOpacity(0.3), width: 2),
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 36),
            ),
            const SizedBox(height: AppSizes.lg),
            Text('Trip Completed!', style: AppTextStyles.h2),
            const SizedBox(height: AppSizes.sm),
            Text('You have arrived at $destination',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center),
            const SizedBox(height: AppSizes.xl),
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.bgDark,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total paid', style: AppTextStyles.bodyMedium),
                  Text(FareCalculator.formatRwf(fare),
                      style: AppTextStyles.price
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            // Rating stars
            Text('Rate your driver', style: AppTextStyles.labelLarge),
            const SizedBox(height: AppSizes.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => Icon(Icons.star_rounded,
                    color: i < 4 ? AppColors.primary : AppColors.border,
                    size: 32),
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            NyarukaButton(
              label: 'Back to Home',
              onPressed: onDone,
              variant: NyarukaButtonVariant.primary,
            ),
            const SizedBox(height: AppSizes.sm),
            NyarukaButton(
              label: 'View Trip History',
              onPressed: onViewHistory,
              variant: NyarukaButtonVariant.ghost,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Map icon button ───────────────────────────────────────
class _MapIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MapIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: AppColors.bgCard.withOpacity(0.95),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: AppSizes.iconMd),
      ),
    );
  }
}

// ── Chat message model ────────────────────────────────────
class _ChatMessage {
  final String text;
  final bool isDriver;
  final String time;
  const _ChatMessage(
      {required this.text, required this.isDriver, required this.time});
}

// ── Dark map style ────────────────────────────────────────
const _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#1a2744"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#746855"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#242f3e"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#243044"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#f5a623"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#17263c"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#263c3f"}]}
]
''';