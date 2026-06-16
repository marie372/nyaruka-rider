import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';

enum _NotifType { trip, gift, promo, system }

class _Notif {
  final String id;
  final String title;
  final String body;
  final _NotifType type;
  final String time;
  final bool isRead;

  const _Notif({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.time,
    this.isRead = false,
  });
}

const _notifs = [
  _Notif(
    id: 'N1',
    title: 'Ride Completed 🏁',
    body: 'Your ride to Kimironko Market is complete. RWF 4,500 debited.',
    type: _NotifType.trip,
    time: '10:24 AM',
    isRead: false,
  ),
  _Notif(
    id: 'N2',
    title: 'Gifted Ride Received 🎁',
    body: 'Eric Nshimiye sent you a ride to Kacyiru. Your driver is on the way!',
    type: _NotifType.gift,
    time: '09:10 AM',
    isRead: false,
  ),
  _Notif(
    id: 'N3',
    title: 'Promo Code Available',
    body: 'Use NYARUKA20 for 20% off your next ride. Valid until June 30.',
    type: _NotifType.promo,
    time: 'Yesterday',
    isRead: true,
  ),
  _Notif(
    id: 'N4',
    title: 'Driver Assigned',
    body: 'Jean-Pierre Habimana is heading to your pickup point. ETA: 3 min.',
    type: _NotifType.trip,
    time: 'Yesterday',
    isRead: true,
  ),
  _Notif(
    id: 'N5',
    title: 'Welcome to Nyaruka! 👋',
    body: 'Your account has been verified. Enjoy your first ride with us.',
    type: _NotifType.system,
    time: 'May 20, 2026',
    isRead: true,
  ),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late List<_Notif> _notifs = List.from(_notifs_const);
  

  late AnimationController _enterCtrl;
  late Animation<double> _enterFade;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _enterFade =
        CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  void _markAllRead() {
    setState(() {
      _notifs = _notifs
          .map((n) => _Notif(
                id: n.id,
                title: n.title,
                body: n.body,
                type: n.type,
                time: n.time,
                isRead: true,
              ))
          .toList();
    });
  }

  int get _unreadCount => _notifs.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: FadeTransition(
          opacity: _enterFade,
          child: Column(
            children: [
              // ── Header ──────────────────────────────
              _NotifHeader(
                unreadCount: _unreadCount,
                onBack: () => context.pop(),
                onMarkAll: _unreadCount > 0 ? _markAllRead : null,
              ),

              // ── List ────────────────────────────────
              Expanded(
                child: _notifs.isEmpty
                    ? _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.lg,
                            vertical: AppSizes.md),
                        itemCount: _notifs.length,
                        itemBuilder: (_, i) => _NotifCard(
                          notif: _notifs[i],
                          onTap: () {
                            setState(() {
                              _notifs[i] = _Notif(
                                id: _notifs[i].id,
                                title: _notifs[i].title,
                                body: _notifs[i].body,
                                type: _notifs[i].type,
                                time: _notifs[i].time,
                                isRead: true,
                              );
                            });
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────
class _NotifHeader extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onBack;
  final VoidCallback? onMarkAll;

  const _NotifHeader({
    required this.unreadCount,
    required this.onBack,
    this.onMarkAll,
  });

  @override
  Widget build(BuildContext context) => Container(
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
            Text('Notifications', style: AppTextStyles.h2),
            if (unreadCount > 0) ...[
              const SizedBox(width: AppSizes.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                ),
                child: Text('$unreadCount',
                    style: AppTextStyles.caption.copyWith(
                        color: AppColors.bgDark,
                        fontWeight: FontWeight.w700)),
              ),
            ],
            const Spacer(),
            if (onMarkAll != null)
              GestureDetector(
                onTap: onMarkAll,
                child: Text('Mark all read',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.primary)),
              ),
          ],
        ),
      );
}

// ── Notif card ────────────────────────────────────────────
class _NotifCard extends StatelessWidget {
  final _Notif notif;
  final VoidCallback onTap;

  const _NotifCard({required this.notif, required this.onTap});

  IconData get _icon {
    switch (notif.type) {
      case _NotifType.trip: return Icons.directions_car_rounded;
      case _NotifType.gift: return Icons.redeem_rounded;
      case _NotifType.promo: return Icons.local_offer_rounded;
      case _NotifType.system: return Icons.info_outline_rounded;
    }
  }

  Color get _color {
    switch (notif.type) {
      case _NotifType.trip: return AppColors.info;
      case _NotifType.gift: return AppColors.primary;
      case _NotifType.promo: return AppColors.success;
      case _NotifType.system: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: AppSizes.sm),
          padding: const EdgeInsets.all(AppSizes.md),
          decoration: BoxDecoration(
            color: notif.isRead
                ? AppColors.bgCard
                : _color.withOpacity(0.06),
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(
              color: notif.isRead
                  ? AppColors.border
                  : _color.withOpacity(0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: _color.withOpacity(0.2)),
                ),
                child: Icon(_icon, color: _color, size: AppSizes.iconMd),
              ),
              const SizedBox(width: AppSizes.md),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(notif.title,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: notif.isRead
                                    ? AppColors.textPrimary
                                    : _color,
                              )),
                        ),
                        if (!notif.isRead)
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                                color: _color, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(notif.body,
                        style: AppTextStyles.bodySmall
                            .copyWith(height: 1.4),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text(notif.time, style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

// ── Empty state ───────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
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
                child: const Icon(Icons.notifications_off_outlined,
                    color: AppColors.textSecondary, size: 32),
              ),
              const SizedBox(height: AppSizes.lg),
              Text('No notifications', style: AppTextStyles.h3),
              const SizedBox(height: AppSizes.sm),
              Text("You're all caught up!",
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}