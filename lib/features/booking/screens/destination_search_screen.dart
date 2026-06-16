import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';

// ── Models ────────────────────────────────────────────────
class _Place {
  final String name;
  final String subtitle;
  final double distance;
  final bool isSaved;
  final bool isRecent;
  final IconData icon;

  const _Place({
    required this.name,
    required this.subtitle,
    required this.distance,
    this.isSaved = false,
    this.isRecent = false,
    required this.icon,
  });
}

// ── Mock data ─────────────────────────────────────────────
const _savedPlaces = [
  _Place(
    name: 'Kigali City Center',
    subtitle: 'Rwanda · 2.5 km',
    distance: 2.5,
    isSaved: true,
    icon: Icons.location_on_rounded,
  ),
  _Place(
    name: 'Kigali International Airport',
    subtitle: 'Rwanda · 12.4 km',
    distance: 12.4,
    isSaved: true,
    icon: Icons.flight_rounded,
  ),
  _Place(
    name: 'Nyabugogo Bus Terminal',
    subtitle: 'Rwanda · 6.8 km',
    distance: 6.8,
    isSaved: true,
    icon: Icons.directions_bus_rounded,
  ),
  _Place(
    name: 'Kigali Convention Centre',
    subtitle: 'Rwanda · 3.1 km',
    distance: 3.1,
    isSaved: true,
    icon: Icons.business_rounded,
  ),
];

const _recentPlaces = [
  _Place(
    name: 'Kigali City Tower',
    subtitle: 'Rwanda',
    distance: 1.2,
    isRecent: true,
    icon: Icons.access_time_rounded,
  ),
  _Place(
    name: 'Kimironko Market',
    subtitle: 'Rwanda',
    distance: 4.5,
    isRecent: true,
    icon: Icons.access_time_rounded,
  ),
];

class DestinationSearchScreen extends StatefulWidget {
  const DestinationSearchScreen({super.key});

  @override
  State<DestinationSearchScreen> createState() =>
      _DestinationSearchScreenState();
}

class _DestinationSearchScreenState extends State<DestinationSearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';
  List<_Place> _results = [];

  // Entrance animation
  late AnimationController _enterController;
  late Animation<double> _enterFade;
  late Animation<Offset> _enterSlide;

  @override
  void initState() {
    super.initState();

    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _enterFade =
        CurvedAnimation(parent: _enterController, curve: Curves.easeOut);
    _enterSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterController, curve: Curves.easeOut));

    _searchController.addListener(_onSearchChanged);

    // Auto-focus the search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _enterController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      _query = q;
      if (q.isEmpty) {
        _results = [];
      } else {
        final all = [..._savedPlaces, ..._recentPlaces];
        _results = all
            .where((p) =>
                p.name.toLowerCase().contains(q) ||
                p.subtitle.toLowerCase().contains(q))
            .toList();
      }
    });
  }

  void _onPlaceSelected(_Place place) {
    context.push(AppRoutes.rideSelection);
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top bar ──────────────────────────────
                _TopBar(
                  controller: _searchController,
                  focusNode: _focusNode,
                  onBack: () => context.pop(),
                  onClear: () {
                    _searchController.clear();
                    _focusNode.requestFocus();
                  },
                  hasText: _query.isNotEmpty,
                ),

                // ── Body ─────────────────────────────────
                Expanded(
                  child: _query.isNotEmpty
                      ? _SearchResults(
                          results: _results,
                          query: _query,
                          onSelect: _onPlaceSelected,
                        )
                      : _DefaultContent(
                          savedPlaces: _savedPlaces,
                          recentPlaces: _recentPlaces,
                          onSelect: _onPlaceSelected,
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

// ── Top search bar ────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onBack;
  final VoidCallback onClear;
  final bool hasText;

  const _TopBar({
    required this.controller,
    required this.focusNode,
    required this.onBack,
    required this.onClear,
    required this.hasText,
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
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 40,
              height: 40,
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

          // Search field
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: AppColors.primary,
                    size: AppSizes.iconMd,
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      style: AppTextStyles.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Where are you going?',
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
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: AppSizes.iconMd,
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: AppSizes.md),

          // Filter / map icon
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: AppColors.textPrimary,
                size: AppSizes.iconMd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Default content (saved + recent) ─────────────────────
class _DefaultContent extends StatelessWidget {
  final List<_Place> savedPlaces;
  final List<_Place> recentPlaces;
  final ValueChanged<_Place> onSelect;

  const _DefaultContent({
    required this.savedPlaces,
    required this.recentPlaces,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      children: [
        // Saved places header
        _SectionHeader(
          title: 'Saved Places',
          action: 'See all',
          onAction: () {},
        ),
        ...savedPlaces.map((p) => _PlaceRow(
              place: p,
              onTap: () => onSelect(p),
              trailing: GestureDetector(
                onTap: () {},
                child: const Icon(
                  Icons.star_border_rounded,
                  color: AppColors.textSecondary,
                  size: AppSizes.iconMd,
                ),
              ),
            )),

        const SizedBox(height: AppSizes.lg),

        // Recent searches header
        _SectionHeader(title: 'Recent Searches'),
        ...recentPlaces.map((p) => _PlaceRow(
              place: p,
              onTap: () => onSelect(p),
              trailing: const Icon(
                Icons.north_west_rounded,
                color: AppColors.textSecondary,
                size: AppSizes.iconSm,
              ),
            )),

        const SizedBox(height: AppSizes.xl),

        // Set on map option
        _MapPickerRow(onTap: () {}),
      ],
    );
  }
}

// ── Search results ────────────────────────────────────────
class _SearchResults extends StatelessWidget {
  final List<_Place> results;
  final String query;
  final ValueChanged<_Place> onSelect;

  const _SearchResults({
    required this.results,
    required this.query,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return _EmptySearch(query: query);
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      itemCount: results.length,
      itemBuilder: (_, i) => _PlaceRow(
        place: results[i],
        query: query,
        onTap: () => onSelect(results[i]),
      ),
    );
  }
}

// ── Empty search state ────────────────────────────────────
class _EmptySearch extends StatelessWidget {
  final String query;
  const _EmptySearch({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: AppColors.textSecondary,
                size: 32,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              'No results for "$query"',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              'Try a different location or place name in Kigali.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg, AppSizes.sm, AppSizes.lg, AppSizes.sm,
      ),
      child: Row(
        children: [
          Text(
            title,
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Place row ─────────────────────────────────────────────
class _PlaceRow extends StatelessWidget {
  final _Place place;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? query;

  const _PlaceRow({
    required this.place,
    required this.onTap,
    this.trailing,
    this.query,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.sm,
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                place.icon,
                color: AppColors.textSecondary,
                size: AppSizes.iconMd,
              ),
            ),

            const SizedBox(width: AppSizes.md),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(
                    text: place.name,
                    query: query ?? '',
                    style: AppTextStyles.labelLarge,
                    highlightStyle: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(place.subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),

            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

// ── Highlight matching text ───────────────────────────────
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final TextStyle highlightStyle;

  const _HighlightText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: style);

    final lower = text.toLowerCase();
    final idx = lower.indexOf(query.toLowerCase());
    if (idx == -1) return Text(text, style: style);

    return Text.rich(TextSpan(children: [
      if (idx > 0) TextSpan(text: text.substring(0, idx), style: style),
      TextSpan(
        text: text.substring(idx, idx + query.length),
        style: highlightStyle,
      ),
      if (idx + query.length < text.length)
        TextSpan(text: text.substring(idx + query.length), style: style),
    ]));
  }
}

// ── Map picker row ────────────────────────────────────────
class _MapPickerRow extends StatelessWidget {
  final VoidCallback onTap;
  const _MapPickerRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: const Icon(
                Icons.map_rounded,
                color: AppColors.primary,
                size: AppSizes.iconMd,
              ),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set location on map', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    'Pin your exact destination',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: AppSizes.iconMd,
            ),
          ],
        ),
      ),
    );
  }
}