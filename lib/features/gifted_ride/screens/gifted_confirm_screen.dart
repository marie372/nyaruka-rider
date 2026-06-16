import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/fare_calculator.dart';
import '../../../shared/widgets/nyaruka_button.dart';

class GiftedConfirmScreen extends StatefulWidget {
  final dynamic user;
  final RideType rideType;
  final int fare;
  final String pickup;
  final String destination;

  const GiftedConfirmScreen({
    super.key,
    this.user,
    this.rideType = RideType.moto,
    this.fare = 1408,
    this.pickup = 'Kigali City Center, Rwanda',
    this.destination = 'Kimironko Market',
  });

  @override
  State<GiftedConfirmScreen> createState() => _GiftedConfirmScreenState();
}

class _GiftedConfirmScreenState extends State<GiftedConfirmScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  bool _sent = false;

  late AnimationController _checkCtrl;
  late Animation<double> _checkScale;
  late Animation<double> _checkFade;

  @override
  void initState() {
    super.initState();
    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _checkScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkCtrl, curve: Curves.elasticOut),
    );
    _checkFade = CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    super.dispose();
  }

  Future<void> _onConfirm() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _sent = true;
    });
    _checkCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: _sent ? _SuccessView(
          userName: 'Marie Laure',
          fare: widget.fare,
          destination: widget.destination,
          onDone: () => context.go(AppRoutes.home),
          onViewWallet: () => context.go(AppRoutes.wallet),
          checkScale: _checkScale,
          checkFade: _checkFade,
        ) : _ConfirmView(
          rideType: widget.rideType,
          fare: widget.fare,
          pickup: widget.pickup,
          destination: widget.destination,
          isLoading: _isLoading,
          onBack: () => context.pop(),
          onConfirm: _onConfirm,
        ),
      ),
    );
  }
}

// ── Confirm view ──────────────────────────────────────────
class _ConfirmView extends StatelessWidget {
  final RideType rideType;
  final int fare;
  final String pickup;
  final String destination;
  final bool isLoading;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  const _ConfirmView({
    required this.rideType,
    required this.fare,
    required this.pickup,
    required this.destination,
    required this.isLoading,
    required this.onBack,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final breakdown = FareCalculator.breakdown(
      type: rideType,
      distanceKm: 8.4,
    );

    return Column(
      children: [
        // ── Header ────────────────────────────────────────
        Container(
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
              Text('Confirm Gifted Ride', style: AppTextStyles.h2),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Recipient card ────────────────────────
                _SectionLabel('Recipient'),
                Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(
                        color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.bgCardLight,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.success.withOpacity(0.4),
                              width: 2),
                        ),
                        child: const Center(
                            child: Text('👩🏾',
                                style: TextStyle(fontSize: 22))),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Marie Laure',
                                style: AppTextStyles.h3),
                            Text('@marie.laure',
                                style: AppTextStyles.bodySmall),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.star_rounded,
                                  color: AppColors.primary, size: 12),
                              const SizedBox(width: 2),
                              Text('4.9 · 34 trips',
                                  style: AppTextStyles.caption
                                      .copyWith(color: AppColors.primary)),
                            ]),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.sm, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.12),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusRound),
                        ),
                        child: Text('Active',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.success)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.xl),

                // ── Route ─────────────────────────────────
                _SectionLabel('Route'),
                Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _RouteRow(
                        color: AppColors.info,
                        label: 'Pickup',
                        value: pickup,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 9),
                        child: Container(
                            width: 1, height: 16, color: AppColors.border),
                      ),
                      _RouteRow(
                        color: AppColors.primary,
                        label: 'Destination',
                        value: destination,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.xl),

                // ── Fare breakdown ────────────────────────
                _SectionLabel('Fare Breakdown'),
                Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _FareRow('Base fare', breakdown.baseFare),
                      _FareRow(
                          'Distance (${breakdown.distanceKm.toStringAsFixed(1)} km)',
                          breakdown.distanceFare),
                      _FareRow('Service fee', breakdown.serviceFee),
                      if (breakdown.surgeAmount > 0)
                        _FareRow(
                            breakdown.surgeLabel ?? 'Surge',
                            breakdown.surgeAmount,
                            color: AppColors.warning),
                      const Divider(color: AppColors.border, height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: AppTextStyles.h3),
                          Text(
                            FareCalculator.formatRwf(breakdown.total),
                            style: AppTextStyles.priceLarge.copyWith(
                                fontSize: 20, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.xl),

                // ── Payment method ────────────────────────
                _SectionLabel('Payment'),
                Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: AppColors.primary,
                            size: AppSizes.iconMd),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Nyaruka Wallet',
                                style: AppTextStyles.labelLarge),
                            Text('Available: RWF 27,450',
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.success)),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: AppSizes.iconMd),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.xl),

                // ── Notice ────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.primary, size: AppSizes.iconMd),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: Text(
                          'Marie Laure will receive an in-app notification and can track the driver in real time.',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.xxxl),
              ],
            ),
          ),
        ),

        // ── Bottom confirm ────────────────────────────────
        Container(
          padding: EdgeInsets.fromLTRB(
            AppSizes.lg, AppSizes.md, AppSizes.lg,
            AppSizes.md + MediaQuery.of(context).padding.bottom,
          ),
          decoration: const BoxDecoration(
            color: AppColors.bgCard,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: NyarukaButton(
            label: '🎁  Send Ride to Marie Laure',
            onPressed: onConfirm,
            isLoading: isLoading,
            variant: NyarukaButtonVariant.primary,
          ),
        ),
      ],
    );
  }
}

// ── Success view ──────────────────────────────────────────
class _SuccessView extends StatelessWidget {
  final String userName;
  final int fare;
  final String destination;
  final VoidCallback onDone;
  final VoidCallback onViewWallet;
  final Animation<double> checkScale;
  final Animation<double> checkFade;

  const _SuccessView({
    required this.userName,
    required this.fare,
    required this.destination,
    required this.onDone,
    required this.onViewWallet,
    required this.checkScale,
    required this.checkFade,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: checkFade,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success icon
            ScaleTransition(
              scale: checkScale,
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppColors.success.withOpacity(0.4), width: 2),
                ),
                child: const Icon(Icons.redeem_rounded,
                    color: AppColors.success, size: 48),
              ),
            ),

            const SizedBox(height: AppSizes.xxl),

            Text('Ride Sent! 🎉', style: AppTextStyles.displayMedium),
            const SizedBox(height: AppSizes.sm),
            Text(
              '$userName has been notified and will see\nthe driver heading to the pickup.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSizes.xxl),

            // Summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.lg),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    label: 'Recipient',
                    value: userName,
                    valueColor: AppColors.textPrimary,
                  ),
                  const Divider(color: AppColors.border, height: 20),
                  _SummaryRow(
                    label: 'Destination',
                    value: destination,
                    valueColor: AppColors.textPrimary,
                  ),
                  const Divider(color: AppColors.border, height: 20),
                  _SummaryRow(
                    label: 'Amount paid',
                    value: FareCalculator.formatRwf(fare),
                    valueColor: AppColors.primary,
                  ),
                  const Divider(color: AppColors.border, height: 20),
                  _SummaryRow(
                    label: 'Status',
                    value: 'Driver searching...',
                    valueColor: AppColors.info,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.xxl),

            NyarukaButton(
              label: 'Back to Home',
              onPressed: onDone,
              variant: NyarukaButtonVariant.primary,
            ),
            const SizedBox(height: AppSizes.sm),
            NyarukaButton(
              label: 'View Wallet',
              onPressed: onViewWallet,
              variant: NyarukaButtonVariant.ghost,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small helpers ─────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.sm),
        child: Text(label,
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.8,
              fontSize: 11,
            )),
      );
}

class _RouteRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _RouteRow(
      {required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.caption),
                Text(value,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      );
}

class _FareRow extends StatelessWidget {
  final String label;
  final int amount;
  final Color? color;
  const _FareRow(this.label, this.amount, {this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            Text(
              FareCalculator.formatRwf(amount),
              style: AppTextStyles.labelLarge.copyWith(
                  color: color ?? AppColors.textPrimary, fontSize: 13),
            ),
          ],
        ),
      );
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  const _SummaryRow(
      {required this.label, required this.value, required this.valueColor});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
          Text(value,
              style:
                  AppTextStyles.labelLarge.copyWith(color: valueColor)),
        ],
      );
}