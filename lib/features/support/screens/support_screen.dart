import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';

class _Conversation {
  final String id;
  final String title;
  final String preview;
  final String date;
  final bool isResolved;
  final bool hasUnread;

  const _Conversation({
    required this.id,
    required this.title,
    required this.preview,
    required this.date,
    required this.isResolved,
    this.hasUnread = false,
  });
}

const _conversations = [
  _Conversation(
    id: 'SUP001',
    title: 'Payment failed',
    preview: 'Your issue has been resolved. The refund...',
    date: 'May 27, 2026',
    isResolved: true,
  ),
  _Conversation(
    id: 'SUP002',
    title: 'Driver took wrong route',
    preview: 'We are reviewing your trip details...',
    date: 'May 25, 2026',
    isResolved: false,
    hasUnread: true,
  ),
];

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  String _query = '';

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
    _searchCtrl.addListener(
        () => setState(() => _query = _searchCtrl.text));
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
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
            child: Column(
              children: [
                // ── Header ──────────────────────────────
                _SupportHeader(onBack: () => context.pop()),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Search bar ───────────────────
                        _SearchBar(
                          controller: _searchCtrl,
                          hasText: _query.isNotEmpty,
                          onClear: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        ),

                        const SizedBox(height: AppSizes.xl),

                        // ── Quick actions ─────────────────
                        Text('Quick Actions', style: AppTextStyles.h3),
                        const SizedBox(height: AppSizes.md),
                        _QuickActions(),

                        const SizedBox(height: AppSizes.xl),

                        // ── FAQs ──────────────────────────
                        Text('Frequently Asked', style: AppTextStyles.h3),
                        const SizedBox(height: AppSizes.md),
                        _FaqSection(),

                        const SizedBox(height: AppSizes.xl),

                        // ── Recent conversations ───────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Recent Conversations',
                                style: AppTextStyles.h3),
                            Text('View all',
                                style: AppTextStyles.labelMedium
                                    .copyWith(color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        ..._conversations.map(
                            (c) => _ConversationRow(conv: c)),

                        const SizedBox(height: AppSizes.xxxl),
                      ],
                    ),
                  ),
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
class _SupportHeader extends StatelessWidget {
  final VoidCallback onBack;
  const _SupportHeader({required this.onBack});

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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Support Center', style: AppTextStyles.h2),
                Text('Nyaruka Transport',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.primary)),
              ],
            ),
            const Spacer(),
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.notifications_none_rounded,
                  color: AppColors.textPrimary, size: AppSizes.iconMd),
            ),
          ],
        ),
      );
}

// ── Search bar ────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool hasText;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.hasText,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusRound),
          border: Border.all(color: AppColors.border),
        ),
        padding:
            const EdgeInsets.symmetric(horizontal: AppSizes.md),
        child: Row(
          children: [
            const Icon(Icons.search_rounded,
                color: AppColors.textSecondary, size: AppSizes.iconMd),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: TextField(
                controller: controller,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'How can we help you?',
                  hintStyle: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (hasText)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: AppSizes.iconMd),
              )
            else
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: AppColors.bgCardLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.tune_rounded,
                    color: AppColors.textSecondary, size: 16),
              ),
          ],
        ),
      );
}

// ── Quick actions ─────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.chat_bubble_outline_rounded, 'Chat with us',
          'Start a conversation', AppColors.primary),
      (Icons.warning_amber_rounded, 'Report an issue',
          'Something went wrong?', AppColors.warning),
      (Icons.help_outline_rounded, 'FAQs',
          'Find quick answers', AppColors.info),
      (Icons.phone_outlined, 'Call Support',
          '+250 788 123 456', AppColors.success),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSizes.sm,
      mainAxisSpacing: AppSizes.sm,
      childAspectRatio: 1.6,
      children: actions.map((a) {
        return GestureDetector(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: a.$4.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(color: a.$4.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(a.$1, color: a.$4, size: AppSizes.iconLg),
                const SizedBox(height: AppSizes.xs),
                Text(a.$2,
                    style: AppTextStyles.labelLarge
                        .copyWith(color: a.$4, fontSize: 12)),
                Text(a.$3,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── FAQ section ───────────────────────────────────────────
class _FaqSection extends StatefulWidget {
  @override
  State<_FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<_FaqSection> {
  int? _expanded;

  static const _faqs = [
    (
      'How is my fare calculated?',
      'Your fare is based on the ride type, distance travelled, service fee, and time of day. Rush hour (7–9am, 5–8pm) applies ×1.5 and night rates (10pm–5am) apply ×1.3.',
    ),
    (
      'Can I cancel my ride?',
      'Yes, you can cancel before the driver arrives. Cancellations after driver arrival may incur a small fee.',
    ),
    (
      'How does Gifted Ride work?',
      'You can send a ride to any Nyaruka user. The fare is deducted from your wallet and your friend receives a notification to track their driver.',
    ),
    (
      'What if my driver doesn\'t show up?',
      'Contact our support team immediately. You will not be charged and we will assign a new driver for you.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: List.generate(_faqs.length, (i) {
            final isOpen = _expanded == i;
            return Column(
              children: [
                InkWell(
                  onTap: () =>
                      setState(() => _expanded = isOpen ? null : i),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.lg,
                        vertical: AppSizes.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(_faqs[i].$1,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: isOpen
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              )),
                        ),
                        AnimatedRotation(
                          turns: isOpen ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: isOpen
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            size: AppSizes.iconMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: isOpen
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(
                              AppSizes.lg, 0, AppSizes.lg, AppSizes.md),
                          child: Text(_faqs[i].$2,
                              style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.5)),
                        )
                      : const SizedBox.shrink(),
                ),
                if (i < _faqs.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.lg),
                    child: Divider(color: AppColors.border, height: 1),
                  ),
              ],
            );
          }),
        ),
      );
}

// ── Conversation row ──────────────────────────────────────
class _ConversationRow extends StatelessWidget {
  final _Conversation conv;
  const _ConversationRow({required this.conv});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {},
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSizes.sm),
          padding: const EdgeInsets.all(AppSizes.md),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(
              color: conv.hasUnread
                  ? AppColors.primary.withOpacity(0.3)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: conv.isResolved
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(
                    color: conv.isResolved
                        ? AppColors.success.withOpacity(0.2)
                        : AppColors.warning.withOpacity(0.2),
                  ),
                ),
                child: Icon(
                  conv.isResolved
                      ? Icons.check_circle_outline_rounded
                      : Icons.pending_outlined,
                  color: conv.isResolved
                      ? AppColors.success
                      : AppColors.warning,
                  size: AppSizes.iconMd,
                ),
              ),
              const SizedBox(width: AppSizes.md),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child: Text(conv.title,
                                style: AppTextStyles.labelLarge)),
                        if (conv.hasUnread)
                          Container(
                            width: 8, height: 8,
                            decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(conv.preview,
                        style: AppTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.sm),

              // Right column
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(conv.date, style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.xs, vertical: 2),
                    decoration: BoxDecoration(
                      color: conv.isResolved
                          ? AppColors.success.withOpacity(0.12)
                          : AppColors.warning.withOpacity(0.12),
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusRound),
                    ),
                    child: Text(
                      conv.isResolved ? 'Resolved' : 'Pending',
                      style: AppTextStyles.caption.copyWith(
                        color: conv.isResolved
                            ? AppColors.success
                            : AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}