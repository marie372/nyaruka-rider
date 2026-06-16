import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';

// ── Ride type model ───────────────────────────────────────
enum RideType { moto, ride, taxi, delivery }

extension RideTypeExt on RideType {
  String get label {
    switch (this) {
      case RideType.moto:     return 'Moto';
      case RideType.ride:     return 'Ride';
      case RideType.taxi:     return 'Taxi';
      case RideType.delivery: return 'Delivery';
    }
  }

  IconData get icon {
    switch (this) {
      case RideType.moto:     return Icons.electric_moped_rounded;
      case RideType.ride:     return Icons.directions_car_rounded;
      case RideType.taxi:     return Icons.local_taxi_rounded;
      case RideType.delivery: return Icons.inventory_2_rounded;
    }
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // Map
  GoogleMapController? _mapController;
  static const _kigali = LatLng(-1.9441, 30.0619);

  // State
  RideType _selectedRide = RideType.moto;
  int _currentNavIndex = 0;

  // Sheet animation
  late AnimationController _sheetController;
  late Animation<double> _sheetAnim;
  bool _sheetExpanded = false;

  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _sheetAnim = CurvedAnimation(
      parent: _sheetController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _toggleSheet() {
    setState(() => _sheetExpanded = !_sheetExpanded);
    if (_sheetExpanded) {
      _sheetController.forward();
    } else {
      _sheetController.reverse();
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    // Apply dark map style
    controller.setMapStyle(_darkMapStyle);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // ── Google Map (full screen) ───────────────────
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: _kigali,
              zoom: 14,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            markers: {
              const Marker(
                markerId: MarkerId('pickup'),
                position: _kigali,
              ),
            },
          ),

          // ── Top search bar ─────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.lg, AppSizes.md, AppSizes.lg, 0,
              ),
              child: Row(
                children: [
                  // Hamburger
                  _IconButton(
                    icon: Icons.menu_rounded,
                    onTap: () {},
                  ),
                  const SizedBox(width: AppSizes.sm),
                  // Search bar
                  Expanded(
                    child: GestureDetector(
                      onTap: () => context.push(AppRoutes.destinationSearch),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.bgCard.withOpacity(0.96),
                          borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.textSecondary,
                              size: AppSizes.iconMd,
                            ),
                            const SizedBox(width: AppSizes.sm),
                            Text(
                              'Where are you going?',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  // Notification
                  _IconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: () {},
                    badge: true,
                  ),
                ],
              ),
            ),
          ),

          // ── My location FAB ────────────────────────────
          Positioned(
            right: AppSizes.lg,
            bottom: 200,
            child: _IconButton(
              icon: Icons.my_location_rounded,
              onTap: () {
                _mapController?.animateCamera(
                  CameraUpdate.newLatLng(_kigali),
                );
              },
            ),
          ),

          // ── Bottom sheet ───────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomSheet(
              selectedRide: _selectedRide,
              isExpanded: _sheetExpanded,
              sheetAnim: _sheetAnim,
              onToggle: _toggleSheet,
              onRideSelected: (r) => setState(() => _selectedRide = r),
              onGoTap: () => context.push(AppRoutes.destinationSearch),
            ),
          ),
        ],
      ),

      // ── Bottom Nav ─────────────────────────────────────
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentNavIndex,
        onTap: (i) {
          setState(() => _currentNavIndex = i);
          switch (i) {
            case 1: context.push(AppRoutes.tripHistory); break;
            case 2: context.push(AppRoutes.wallet); break;
            case 3: context.push(AppRoutes.profile); break;
            default: break;
          }
        },
      ),
    );
  }
}

// ── Bottom sheet widget ───────────────────────────────────
class _BottomSheet extends StatelessWidget {
  final RideType selectedRide;
  final bool isExpanded;
  final Animation<double> sheetAnim;
  final VoidCallback onToggle;
  final ValueChanged<RideType> onRideSelected;
  final VoidCallback onGoTap;

  const _BottomSheet({
    required this.selectedRide,
    required this.isExpanded,
    required this.sheetAnim,
    required this.onToggle,
    required this.onRideSelected,
    required this.onGoTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.md),
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.bgCardLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: AppSizes.md),

          // Collapsed pill / expanded content
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
            child: isExpanded
                ? _ExpandedSheet(
                    onGoTap: onGoTap,
                    onCollapse: onToggle,
                  )
                : _CollapsedPill(onTap: onToggle),
          ),

          const SizedBox(height: AppSizes.md),

          // Ride type selector (always visible)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
            child: Row(
              children: RideType.values.map((r) {
                final isSelected = r == selectedRide;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onRideSelected(r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(
                        right: r != RideType.delivery ? AppSizes.sm : 0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.12)
                            : AppColors.bgDark,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            r.icon,
                            size: AppSizes.iconLg,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            r.label,
                            style: AppTextStyles.caption.copyWith(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSizes.lg),
        ],
      ),
    );
  }
}

// ── Collapsed pill ────────────────────────────────────────
class _CollapsedPill extends StatelessWidget {
  final VoidCallback onTap;
  const _CollapsedPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
          decoration: BoxDecoration(
            color: AppColors.bgDark,
            borderRadius: BorderRadius.circular(AppSizes.radiusRound),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: AppSizes.iconMd,
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  'Where are you going?',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: AppSizes.iconMd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Expanded sheet ────────────────────────────────────────
class _ExpandedSheet extends StatelessWidget {
  final VoidCallback onGoTap;
  final VoidCallback onCollapse;
  const _ExpandedSheet({required this.onGoTap, required this.onCollapse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Plan your ride', style: AppTextStyles.h3),
              const Spacer(),
              GestureDetector(
                onTap: onCollapse,
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                  size: AppSizes.iconMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          // Pickup
          _LocationRow(
            icon: Icons.circle,
            iconColor: AppColors.info,
            label: 'Pick up',
            value: 'Kigali City Center, Rwanda',
          ),
          // Connector line
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Container(width: 1, height: 16, color: AppColors.border),
          ),
          // Destination
          GestureDetector(
            onTap: onGoTap,
            child: _LocationRow(
              icon: Icons.location_on_rounded,
              iconColor: AppColors.primary,
              label: 'Service to?',
              value: 'Enter destination',
              isPlaceholder: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isPlaceholder;

  const _LocationRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.bgDark,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isPlaceholder
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
            size: AppSizes.iconSm,
          ),
        ],
      ),
    );
  }
}

// ── Icon button ───────────────────────────────────────────
class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;
  const _IconButton({required this.icon, required this.onTap, this.badge = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.bgCard.withOpacity(0.95),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.textPrimary, size: AppSizes.iconMd),
          ),
          if (badge)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bgDark, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Bottom nav ────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  static const _items = [
    (Icons.home_rounded, Icons.home_outlined, 'Home'),
    (Icons.history_rounded, Icons.history_outlined, 'History'),
    (Icons.account_balance_wallet_rounded, Icons.account_balance_wallet_outlined, 'Wallet'),
    (Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.bottomNavHeight + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Row(
        children: List.generate(_items.length, (i) {
          final isActive = i == currentIndex;
          final item = _items[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isActive ? item.$1 : item.$2,
                      key: ValueKey(isActive),
                      color: isActive
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: AppSizes.iconLg,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$3,
                    style: AppTextStyles.caption.copyWith(
                      color: isActive
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Dark map style JSON ───────────────────────────────────
const _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#1a2744"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#746855"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#242f3e"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#d59563"}]},
  {"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#d59563"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#263c3f"}]},
  {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#6b9a76"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#243044"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#212a37"}]},
  {"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#9ca5b3"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#f5a623"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#1f2835"}]},
  {"featureType":"road.highway","elementType":"labels.text.fill","stylers":[{"color":"#f3d19c"}]},
  {"featureType":"transit","elementType":"geometry","stylers":[{"color":"#2f3948"}]},
  {"featureType":"transit.station","elementType":"labels.text.fill","stylers":[{"color":"#d59563"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#17263c"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#515c6d"}]},
  {"featureType":"water","elementType":"labels.text.stroke","stylers":[{"color":"#17263c"}]}
]
''';