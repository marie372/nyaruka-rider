import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/fare_calculator.dart';
import '../../../shared/widgets/nyaruka_button.dart';

class RideSelectionScreen extends StatefulWidget {
  /// Pass real distance from maps service; defaults to mock 8.4km
  final double distanceKm;
  final String pickup;
  final String destination;

  const RideSelectionScreen({
    super.key,
    this.distanceKm = 8.4,
    this.pickup = 'Kigali City Center, Rwanda',
    this.destination = 'Kimironko Market',
  });

  @override
  State<RideSelectionScreen> createState() => _RideSelectionScreenState();
}

class _RideSelectionScreenState extends State<RideSelectionScreen>
    with SingleTickerProviderStateMixin {
  RideType _selected = RideType.moto;
  bool _isGifted = false;

  late AnimationController _enterCtrl;
  late Animation<double> _enterFade;
  late Animation<Offset> _enterSlide;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..forward();
    _enterFade =
        CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _enterSlide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  int _fare(RideType type) => FareCalculator.calculate(
        type: type,
        distanceKm: widget.distanceKm,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: FadeTransition(
          opacity: _enterFade,
          child: SlideTransition(
            position: _enterSlide,
            child: Column(
              children: [
                // ── Header ────────────────────────────────
                _Header(
                  pickup: widget.pickup,
                  destination: widget.destination,
                  distanceKm: widget.distanceKm,
                  onBack: () => context.pop(),
                ),

                // ── Surge banner (if applicable) ──────────
                _SurgeBanner(),

                // ── Ride options list ─────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.lg,
                      vertical: AppSizes.md,
                    ),
                    children: [
                      ...RideType.values.map((type) => _RideOptionCard(
                            type: type,
                            fare: _fare(type),
                            isSelected: _selected == type,
                            onTap: () => setState(() => _selected = type),
                          )),
                      const SizedBox(height: AppSizes.lg),

                      // ── Gifted Ride toggle ────────────────
                      _GiftedRideToggle(
                        enabled: _isGifted,
                        onToggle: (v) => setState(() => _isGifted = v),
                      ),
                    ],
                  ),
                ),

                // ── Bottom confirm ────────────────────────
                _ConfirmBar(
                  selected: _selected,
                  fare: _fare(_selected),
                  isGifted: _isGifted,
                  onConfirm: () {
                    if (_isGifted) {
                      context.push(AppRoutes.giftedRide, extra: {
                        'rideType': _selected,
                        'fare': _fare(_selected),
                        'pickup': widget.pickup,
                        'destination': widget.destination,
                      });
                    } else {
                      context.push(AppRoutes.driverTracking, extra: {
                        'rideType': _selected,
                        'fare': _fare(_selected),
                        'pickup': widget.pickup,
                        'destination': widget.destination,
                        'distanceKm': widget.distanceKm,
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final String pickup;
  final String destination;
  final double distanceKm;
  final VoidCallback onBack;

  const _Header({
    required this.pickup,
    required this.destination,
    required this.distanceKm,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                    size: AppSizes.iconMd,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Text('Choose a Ride', style: AppTextStyles.h2),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          // Route summary
          Container(
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                // Route icons
                Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.info,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 20,
                      color: AppColors.border,
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSizes.md),
                // Route labels
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pickup,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: AppSizes.lg),
                      Text(destination,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                // Distance
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '${distanceKm.toStringAsFixed(1)} km',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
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

// ── Surge banner ──────────────────────────────────────────
class _SurgeBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final isRush = (hour >= 7 && hour < 9) || (hour >= 17 && hour < 20);
    final isNight = hour >= 22 || hour < 5;
    if (!isRush && !isNight) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSizes.lg, AppSizes.md, AppSizes.lg, 0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded,
              color: AppColors.warning, size: AppSizes.iconMd),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(
              isRush
                  ? 'Rush hour pricing active — fares are ×1.5'
                  : 'Night rate active — fares are ×1.3',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ride option card ──────────────────────────────────────
class _RideOptionCard extends StatelessWidget {
  final RideType type;
  final int fare;
  final bool isSelected;
  final VoidCallback onTap;

  const _RideOptionCard({
    required this.type,
    required this.fare,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.md,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.08)
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Left accent bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 3,
              height: 40,
              margin: const EdgeInsets.only(right: AppSizes.md),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.bgDark,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Icon(
                type.icon,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary,
                size: AppSizes.iconLg,
              ),
            ),

            const SizedBox(width: AppSizes.md),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.label,
                    style: AppTextStyles.h3.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${type.etaMinutes} min away · ${type.subtitle}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),

            // Price
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  FareCalculator.formatRwf(fare),
                  style: AppTextStyles.price.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
                if (isSelected)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.bgDark,
                      size: 13,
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

// ── Gifted ride toggle ────────────────────────────────────
class _GiftedRideToggle extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const _GiftedRideToggle({required this.enabled, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onToggle(!enabled),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primary.withOpacity(0.08)
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: enabled ? AppColors.primary : AppColors.border,
            width: enabled ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: enabled
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.bgDark,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Icon(
                Icons.redeem_rounded,
                color: enabled ? AppColors.primary : AppColors.textSecondary,
                size: AppSizes.iconLg,
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send ride to a friend',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: enabled
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      )),
                  const SizedBox(height: 2),
                  Text(
                    'Pay and send this ride to another Nyaruka user',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            Switch(
              value: enabled,
              onChanged: onToggle,
              activeColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withOpacity(0.3),
              inactiveThumbColor: AppColors.textSecondary,
              inactiveTrackColor: AppColors.bgDark,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Confirm bottom bar ────────────────────────────────────
class _ConfirmBar extends StatelessWidget {
  final RideType selected;
  final int fare;
  final bool isGifted;
  final VoidCallback onConfirm;

  const _ConfirmBar({
    required this.selected,
    required this.fare,
    required this.isGifted,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.md,
        AppSizes.lg,
        AppSizes.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Summary row
          Row(
            children: [
              Icon(selected.icon,
                  color: AppColors.primary, size: AppSizes.iconLg),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(selected.label, style: AppTextStyles.labelLarge),
                    Text(
                      isGifted ? 'Gifted Ride' : 'Wallet payment',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Text(
                FareCalculator.formatRwf(fare),
                style: AppTextStyles.price.copyWith(
                  color: AppColors.primary,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          NyarukaButton(
            label: isGifted ? '🎁  Choose Friend & Confirm' : 'Continue',
            onPressed: onConfirm,
            variant: NyarukaButtonVariant.primary,
          ),
        ],
      ),
    );
  }
}