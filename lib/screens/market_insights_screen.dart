import 'package:flutter/material.dart';

import '../models/market_insights.dart';
import '../services/insights_loader.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_top_bar.dart';

/// CommiLink's price limit for one service (supabase/schema_v2.sql).
const double _priceCap = 50000;

const _onBrandSoft = Color(0xB8FFFFFF);
const _glass = Color(0x1FFFFFFF);
const _glassStrong = Color(0x26FFFFFF);

const List<String> _categories = ['Design', 'Programming', 'Video', 'Writing'];
const List<String> _tierOrder = ['basic', 'standard', 'premium'];

IconData _iconFor(String category) => switch (category) {
      'Design' => Icons.brush_rounded,
      'Programming' => Icons.code_rounded,
      'Video' => Icons.movie_rounded,
      'Writing' => Icons.article_rounded,
      _ => Icons.more_horiz_rounded,
    };

String _capital(String s) => s[0].toUpperCase() + s.substring(1);

String _percent(double share) => '${(share * 100).toStringAsFixed(1)}%';

String _days(double? d) {
  if (d == null) return '';
  final n = d.round();
  return n == 1 ? '1 day' : '$n days';
}

/// Market Insights: typical advertised prices and delivery times per category
/// and package tier, from the Data Science analysis of the Fiverr Gigs data.
class MarketInsightsScreen extends StatefulWidget {
  const MarketInsightsScreen({super.key});

  @override
  State<MarketInsightsScreen> createState() => _MarketInsightsScreenState();
}

class _MarketInsightsScreenState extends State<MarketInsightsScreen> {
  final Future<Insights> _future = loadInsights();
  String _category = 'Design';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Market insights'),
            Expanded(
              child: FutureBuilder<Insights>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Could not load the insights.', style: AppText.body14),
                    );
                  }
                  final data = snapshot.data;
                  if (data == null) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.wine700),
                    );
                  }
                  return _content(data);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(Insights data) {
    final category = data.categories[_category];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        _IntroCard(total: data.totalListings),
        const SizedBox(height: 20),
        Row(
          children: [
            for (var i = 0; i < _categories.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _CategoryTile(
                  name: _categories[i],
                  selected: _categories[i] == _category,
                  onTap: () => setState(() => _category = _categories[i]),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: category == null
              ? const SizedBox.shrink()
              : _CategoryView(
                  key: ValueKey(_category),
                  name: _category,
                  insight: category,
                ),
        ),
        const SizedBox(height: 24),
        _ShareCard(data: data, selected: _category),
        const SizedBox(height: 16),
        Text(
          'Source: Fiverr Gigs dataset (Ahad690, Hugging Face, CC BY 4.0), '
          '${formatPeso(data.totalListings).replaceFirst('₱', '')} deduplicated records. '
          'Prices converted at ₱${data.usdToPhp.toStringAsFixed(4)} per US dollar (BSP). '
          'These are advertised prices, not what clients paid, and not Philippine market rates.',
          style: AppText.caption11,
        ),
      ],
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.total});
  final int total;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: double.infinity,
        color: AppColors.wine900,
        padding: const EdgeInsets.all(22),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(right: -70, top: -90, child: _Circle(size: 210)),
            const Positioned(right: 40, bottom: -70, child: _Circle(size: 110)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Pill(
                  icon: Icons.insights_rounded,
                  label: 'Fiverr Gigs · ${formatPeso(total).replaceFirst('₱', '')} records',
                ),
                const SizedBox(height: 14),
                Text(
                  'What freelance work costs',
                  style: AppText.heading20.copyWith(color: AppColors.textOnBrand),
                ),
                const SizedBox(height: 6),
                Text(
                  'Typical advertised prices and delivery times for each package tier, '
                  'so clients and freelancers have a fair reference before they book.',
                  style: AppText.small12.copyWith(color: _onBrandSoft),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: _glass, shape: BoxShape.circle),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _glassStrong,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.peach400),
          const SizedBox(width: 6),
          Text(label, style: AppText.caption11.copyWith(color: AppColors.textOnBrand)),
        ],
      ),
    );
  }
}

/// One of the four CommiLink categories, as a tappable tile.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.textOnBrand : AppColors.wine700;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.wine700 : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? AppColors.wine700 : AppColors.border),
            boxShadow: selected
                ? const [
                    BoxShadow(color: Color(0x473E0A1F), offset: Offset(0, 6), blurRadius: 14),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(_iconFor(name), size: 20, color: fg),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption11.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stats and the three package tiers for the selected category.
class _CategoryView extends StatelessWidget {
  const _CategoryView({super.key, required this.name, required this.insight});
  final String name;
  final CategoryInsight insight;

  @override
  Widget build(BuildContext context) {
    final tiers = [
      for (final t in _tierOrder)
        if (insight.tiers[t] != null) MapEntry(t, insight.tiers[t]!),
    ];
    var top = 1.0;
    for (final e in tiers) {
      if (e.value.p75 > top) top = e.value.p75;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                value: formatPeso(insight.listings).replaceFirst('₱', ''),
                label: 'records',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _Stat(value: _percent(insight.share), label: 'of the sample')),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(
                value: insight.medianRating == null
                    ? '–'
                    : insight.medianRating!.toStringAsFixed(2),
                label: 'median rating',
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text('Price by package', style: AppText.title16)),
            Text('bar = middle half · line = median', style: AppText.caption11),
          ],
        ),
        const SizedBox(height: 10),
        for (final e in tiers) ...[
          _TierCard(tier: e.key, stat: e.value, top: top),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppText.title16.copyWith(color: AppColors.wine700)),
          Text(label, style: AppText.caption11),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({required this.tier, required this.stat, required this.top});
  final String tier;
  final TierStat stat;
  final double top;

  @override
  Widget build(BuildContext context) {
    final premium = tier == 'premium';
    final standard = tier == 'standard';
    final overCap = stat.median > _priceCap
        ? 'Typical price is above CommiLink\'s ₱50,000 cap'
        : stat.p75 > _priceCap
            ? 'The top quarter is above CommiLink\'s ₱50,000 cap'
            : null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0F3E0A1F), offset: Offset(0, 4), blurRadius: 12),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: premium
                      ? AppColors.wine700
                      : standard
                          ? AppColors.peach400
                          : AppColors.peach100,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _capital(tier),
                  style: AppText.caption11.copyWith(
                    color: premium ? AppColors.textOnBrand : AppColors.wine900,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('usually ${_days(stat.deliveryDays)}', style: AppText.small12Medium),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: stat.median),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  formatPeso(v),
                  style: AppText.heading24.copyWith(color: AppColors.wine700),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('median', style: AppText.small12),
              ),
            ],
          ),
          Text(
            'Middle half: ${formatPeso(stat.p25)} to ${formatPeso(stat.p75)} · '
            '${stat.count} packages',
            style: AppText.small12,
          ),
          const SizedBox(height: 12),
          _RangeBar(stat: stat, top: top),
          if (overCap != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.danger),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    overCap,
                    style: AppText.caption11.copyWith(color: AppColors.danger),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Middle half of prices (25th to 75th percentile) with the median marked,
/// on one scale per category. A red tick marks the ₱50,000 cap.
class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.stat, required this.top});
  final TierStat stat;
  final double top;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        double x(double v) => (w * (v / top)).clamp(0.0, w).toDouble();
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => SizedBox(
            height: 14,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  top: 3,
                  bottom: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.muted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Positioned(
                  left: x(stat.p25),
                  width: (x(stat.p75) - x(stat.p25)) * t,
                  top: 3,
                  bottom: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.wine500,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                if (t > 0.6)
                  Positioned(
                    left: (x(stat.median) - 1.5).clamp(0.0, w - 3).toDouble(),
                    width: 3,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.peach400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                if (top > _priceCap)
                  Positioned(
                    left: (x(_priceCap) - 1).clamp(0.0, w - 2).toDouble(),
                    width: 2,
                    top: -2,
                    bottom: -2,
                    child: Container(color: AppColors.danger),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Where the records sit across categories, including work outside CommiLink's four.
class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.data, required this.selected});
  final Insights data;
  final String selected;

  @override
  Widget build(BuildContext context) {
    final names = [..._categories, 'Other'];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Where the listings are', style: AppText.title16),
          const SizedBox(height: 2),
          Text(
            '"Other" is work outside CommiLink\'s four categories, such as data and digital marketing.',
            style: AppText.small12,
          ),
          const SizedBox(height: 14),
          for (final name in names)
            _ShareRow(
              name: name,
              share: data.categories[name]?.share ?? 0,
              highlight: name == selected,
              outside: name == 'Other',
            ),
        ],
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.name,
    required this.share,
    required this.highlight,
    required this.outside,
  });

  final String name;
  final double share;
  final bool highlight;
  final bool outside;

  @override
  Widget build(BuildContext context) {
    final color = highlight
        ? AppColors.wine700
        : outside
            ? AppColors.textTertiary
            : AppColors.peach400;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(_iconFor(name), size: 16, color: highlight ? AppColors.wine700 : AppColors.textTertiary),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: Text(
              name,
              style: highlight ? AppText.small12Medium.copyWith(color: AppColors.wine700) : AppText.small12,
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: share),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 10,
                  backgroundColor: AppColors.muted,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 44,
            child: Text(
              _percent(share),
              textAlign: TextAlign.right,
              style: AppText.small12Medium.copyWith(
                color: highlight ? AppColors.wine700 : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
