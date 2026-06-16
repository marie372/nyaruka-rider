import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/fare_calculator.dart';

enum _TripStatus { completed, cancelled, gifted }

class _Trip {
  final String id;
  final String pickup;
  final String destination;
  final double distanceKm;
  final int fare;
  final _TripStatus status;
  final RideType rideType;
  final String date;
  final String time;
  final String driverName;
  final String driverAvatar;
  final bool isGifted;
  final String? giftedTo;

  const _Trip({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.distanceKm,
    required this.fare,
    required this.status,
    required this.rideType,
    required this.date,
    required this.time,
    required this.driverName,
    required this.driverAvatar,
    this.isGifted = false,
    this.giftedTo,
  });
}

const _trips = [
  _Trip(
    id: 'NYA-001',
    pickup: 'Kigali City Tower',
    destination: 'Kimironko Market',
    distanceKm: 8.4,
    fare: 4500,
    status: _TripStatus.completed,
    rideType: RideType.ride,
    date: 'Today · 27 May 2026',
    time: '10:24 AM',
    driverName: 'Jean-Pierre H.',
    driverAvatar: '👨🏾',
  ),
  _Trip(
    id: 'NYA-002',
    pickup: 'Airport',
    destination: 'City Center',
    distanceKm: 12.4,
    fare: 0,
    status: _TripStatus.cancelled,
    rideType: RideType.taxi,
    date: 'Today · 27 May 2026',
    time: '09:15 AM',
    driverName: 'Samuel K.',
    driverAvatar: '👨🏿',
  ),
  _Trip(
    id: 'NYA-003',
    pickup: 'City Center',
    destination: 'Nyabugogo',
    distanceKm: 6.8,
    fare: 2500,
    status: _TripStatus.completed,
    rideType: RideType.taxi,
    date: 'Yesterday · 26 May 2026',
    time: '02:44 PM',
    driverName: 'Eric N.',
    driverAvatar: '👨🏾',
  ),
  _Trip(
    id: 'NYA-004',
    pickup: 'Remera',
    destination: 'Kacyiru',
    distanceKm: 4.2,
    fare: 1200,
    status: _TripStatus.gifted,
    rideType: RideType.moto,
    date: 'Yesterday · 26 May 2026',
    time: '11:30 AM',
    driverName: 'Patrick M.',
    driverAvatar: '👨🏿',
    isGifted: true,
    giftedTo: 'Marie Laure',
  ),
];

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  _TripStatus? _filter; // null = all

  List<_Trip> get _filtered => _filter == null
      ? _trips
      : _trips.where((t) => t.status == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────
            _HistoryHeader(onBack: () => context.pop()),

            // ── Filters ────────────────────────────────
            _FilterBar(
              current: _filter,
              onSelect: (f) => setState(() => _filter = f),
            ),

            // ── List ───────────────────────────────────
            Expanded(
              child: _filtered.isEmpty
                  ? _EmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.lg, vertical: AppSizes.md),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final trip = _filtered[i];
                        final showDateHeader = i == 0 ||
                            _filtered[i - 1].date != trip.date;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showDateHeader)
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: AppSizes.lg,
                                    bottom: AppSizes.sm),
                                child: Text(trip.date,
                                    style: AppTextStyles.labelMedium.copyWith(
                                        color: AppColors.textSecondary)),
                              ),
                            _TripCard(
                              trip: trip,
                              onTap: () {},
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────
class _HistoryHeader extends StatelessWidget {
  final VoidCallback onBack;
  const _HistoryHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.md),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.textPrimary, size: AppSizes.iconMd),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Text('Trip History', style: AppTextStyles.h2),
        ],
      ),
    );
  }
}

// ── Filter bar ─────────────────────────────────────────────
class _FilterBar extends StatelessWidget {
  final _TripStatus? current;
  final ValueChanged<_TripStatus?> onSelect;

  const _FilterBar({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final filters = <_TripStatus?, String>{
      null: 'All',
      _TripStatus.completed: 'Completed',
      _TripStatus.cancelled: 'Cancelled',
      _TripStatus.gifted: 'Gifted',
    };

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: filters.entries.map((e) {
          final isActive = current == e.key;
          return GestureDetector(
            onTap: () => onSelect(e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(
                  vertical: AppSizes.sm, horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  e.value,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: isActive ? AppColors.bgDark : AppColors.textSecondary,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Trip card ───────────────────────────────────────────────
class _TripCard extends StatelessWidget {
  final _Trip trip;
  final VoidCallback onTap;
  const _TripCard({required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSizes.md),
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            // Top row: driver + status
            Row(
              children: [
                // Driver avatar
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.bgCardLight,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(trip.driverAvatar,
                        style: const TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            trip.isGifted
                                ? 'Gifted to ${trip.giftedTo}'
                                : '${trip.rideType.label} Ride',
                            style: AppTextStyles.labelLarge,
                          ),
                          if (trip.isGifted) ...[
                            const SizedBox(width: AppSizes.xs),
                            const Icon(Icons.redeem_rounded,
                                color: AppColors.primary, size: 14),
                          ],
                        ],
                      ),
                      Text(
                        '${trip.pickup} → ${trip.destination}',
                        style: AppTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: trip.status),
              ],
            ),

            const SizedBox(height: AppSizes.md),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: AppSizes.md),

            // Bottom row: distance + time + fare
            Row(
              children: [
                Icon(Icons.route_rounded,
                    color: AppColors.textSecondary, size: AppSizes.iconSm),
                const SizedBox(width: 4),
                Text('${trip.distanceKm} km',
                    style: AppTextStyles.bodySmall),
                const SizedBox(width: AppSizes.md),
                Icon(Icons.schedule_rounded,
                    color: AppColors.textSecondary, size: AppSizes.iconSm),
                const SizedBox(width: 4),
                Text(trip.time, style: AppTextStyles.bodySmall),
                const Spacer(),
                Text(
                  trip.status == _TripStatus.cancelled
                      ? 'RWF 0'
                      : FareCalculator.formatRwf(trip.fare),
                  style: AppTextStyles.price.copyWith(
                    color: trip.status == _TripStatus.cancelled
                        ? AppColors.error
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Status badge ────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final _TripStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case _TripStatus.completed:
        color = AppColors.success; label = 'Completed'; break;
      case _TripStatus.cancelled:
        color = AppColors.error; label = 'Cancelled'; break;
      case _TripStatus.gifted:
        color = AppColors.primary; label = 'Gifted'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.sm, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusRound),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: AppTextStyles.caption.copyWith(
              color: color, fontWeight: FontWeight.w600)),
    );
  }
}

// ── Empty state ─────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.history_rounded,
                  color: AppColors.textSecondary, size: 32),
            ),
            const SizedBox(height: AppSizes.lg),
            Text('No trips yet', style: AppTextStyles.h3),
            const SizedBox(height: AppSizes.sm),
            Text(
              'Your completed rides will appear here.\nReady to take your first trip?',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.xl),
            GestureDetector(
              onTap: () => context.go(AppRoutes.home),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.xl, vertical: AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                ),
                child: Text('Book a Ride',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.bgDark)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}