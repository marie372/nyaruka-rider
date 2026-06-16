import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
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
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  void _onLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: Text('Logout', style: AppTextStyles.h3),
        content: Text(
          'Are you sure you want to logout?',
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                    AppTextStyles.labelLarge.copyWith(color: AppColors.primary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go(AppRoutes.login);
            },
            child: Text('Logout',
                style:
                    AppTextStyles.labelLarge.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: FadeTransition(
          opacity: _enterFade,
          child: SlideTransition(
            position: _enterSlide,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ── Header ───────────────────────────
                  _ProfileHeader(),

                  // ── Avatar + info ─────────────────────
                  _ProfileHero(),

                  // ── Stats row ────────────────────────
                  _StatsRow(),

                  const SizedBox(height: AppSizes.xl),

                  // ── Menu groups ───────────────────────
                  _MenuGroup(
                    title: 'Account',
                    items: [
                      _MenuItem(
                        icon: Icons.person_outline_rounded,
                        label: 'Personal Information',
                        onTap: () {},
                      ),
                      _MenuItem(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Payment Methods',
                        onTap: () => context.push(AppRoutes.wallet),
                      ),
                      _MenuItem(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'My Wallet',
                        onTap: () => context.push(AppRoutes.wallet),
                        trailing: _WalletBadge(),
                      ),
                      _MenuItem(
                        icon: Icons.history_rounded,
                        label: 'Trip History',
                        onTap: () => context.push(AppRoutes.tripHistory),
                      ),
                    ],
                  ),

                  _MenuGroup(
                    title: 'Preferences',
                    items: [
                      _MenuItem(
                        icon: Icons.notifications_none_rounded,
                        label: 'Notifications',
                        onTap: () =>
                            context.push(AppRoutes.notifications),
                        trailing: _NotifBadge(),
                      ),
                      _MenuItem(
                        icon: Icons.language_rounded,
                        label: 'Language',
                        onTap: () {},
                        trailing: Text('English',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textSecondary)),
                      ),
                      _MenuItem(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: () {},
                      ),
                    ],
                  ),

                  _MenuGroup(
                    title: 'Support',
                    items: [
                      _MenuItem(
                        icon: Icons.help_outline_rounded,
                        label: 'Help & Support',
                        onTap: () => context.push(AppRoutes.support),
                      ),
                      _MenuItem(
                        icon: Icons.privacy_tip_outlined,
                        label: 'Privacy Policy',
                        onTap: () {},
                      ),
                      _MenuItem(
                        icon: Icons.description_outlined,
                        label: 'Terms of Service',
                        onTap: () {},
                      ),
                    ],
                  ),

                  // ── Logout ────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSizes.lg, 0, AppSizes.lg, AppSizes.xl),
                    child: GestureDetector(
                      onTap: _onLogout,
                      child: Container(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.08),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                          border: Border.all(
                              color: AppColors.error.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.logout_rounded,
                                color: AppColors.error,
                                size: AppSizes.iconMd),
                            const SizedBox(width: AppSizes.sm),
                            Text('Logout',
                                style: AppTextStyles.button
                                    .copyWith(color: AppColors.error)),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSizes.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Profile header ────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.md),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Text('My Profile', style: AppTextStyles.h2),
            const Spacer(),
            GestureDetector(
              onTap: () {},
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.notifications_none_rounded,
                    color: AppColors.textPrimary, size: AppSizes.iconMd),
              ),
            ),
          ],
        ),
      );
}

// ── Profile hero ──────────────────────────────────────────
class _ProfileHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.4), width: 3),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 16)
                    ],
                  ),
                  child: const Center(
                      child: Text('👩🏾', style: TextStyle(fontSize: 40))),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.bgDark, width: 2),
                      ),
                      child: const Icon(Icons.edit_rounded,
                          color: AppColors.bgDark, size: 14),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSizes.md),

            // Name + verified
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Marie Laure', style: AppTextStyles.h2),
                const SizedBox(width: AppSizes.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.sm, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.12),
                    borderRadius:
                        BorderRadius.circular(AppSizes.radiusRound),
                    border: Border.all(
                        color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_rounded,
                          color: AppColors.success, size: 12),
                      const SizedBox(width: 3),
                      Text('Verified',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.success)),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSizes.xs),
            Text('+250 790 75 00 00',
                style: AppTextStyles.bodySmall),
            Text('marielaure@email.com',
                style: AppTextStyles.bodySmall),
          ],
        ),
      );
}

// ── Stats row ─────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _StatItem(value: '34', label: 'Total Trips'),
              _StatDivider(),
              _StatItem(value: '4.9', label: 'Rating', icon: Icons.star_rounded),
              _StatDivider(),
              _StatItem(value: 'Gold', label: 'Member', isGold: true),
            ],
          ),
        ),
      );
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final bool isGold;

  const _StatItem({
    required this.value,
    required this.label,
    this.icon,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.primary, size: 14),
                  const SizedBox(width: 3),
                ],
                Text(
                  value,
                  style: AppTextStyles.h2.copyWith(
                    color: isGold ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      );
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
      width: 1, height: 36, color: AppColors.border);
}

// ── Menu group ────────────────────────────────────────────
class _MenuGroup extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _MenuGroup({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.lg, 0, AppSizes.lg, AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.sm),
              child: Text(title,
                  style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 0.8,
                      fontSize: 11)),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: List.generate(items.length, (i) {
                  return Column(
                    children: [
                      items[i],
                      if (i < items.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: AppSizes.lg),
                          child: Divider(
                              color: AppColors.border, height: 1),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      );
}

// ── Menu item ─────────────────────────────────────────────
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg, vertical: AppSizes.md),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.bgDark,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(icon,
                    color: AppColors.textSecondary, size: AppSizes.iconMd),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                  child: Text(label, style: AppTextStyles.labelLarge)),
              if (trailing != null) ...[
                trailing!,
                const SizedBox(width: AppSizes.sm),
              ],
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary, size: AppSizes.iconMd),
            ],
          ),
        ),
      );
}

// ── Wallet badge ──────────────────────────────────────────
class _WalletBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(AppSizes.radiusRound),
        ),
        child: Text('RWF 27,450',
            style: AppTextStyles.caption
                .copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
      );
}

// ── Notif badge ───────────────────────────────────────────
class _NotifBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
            color: AppColors.error, shape: BoxShape.circle),
        child: const Center(
          child: Text('3',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700)),
        ),
      );
}