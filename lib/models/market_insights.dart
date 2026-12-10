/// Price and delivery summary of one package tier (basic/standard/premium).
class TierStat {
  const TierStat({
    required this.count,
    required this.p25,
    required this.median,
    required this.p75,
    this.deliveryDays,
  });

  factory TierStat.fromMap(Map<String, dynamic> m) {
    final price = m['price_php'] as Map<String, dynamic>;
    return TierStat(
      count: (m['n'] as num).toInt(),
      p25: (price['p25'] as num).toDouble(),
      median: (price['median'] as num).toDouble(),
      p75: (price['p75'] as num).toDouble(),
      deliveryDays: (m['delivery_days_median'] as num?)?.toDouble(),
    );
  }

  final int count;
  final double p25;
  final double median;
  final double p75;
  final double? deliveryDays;
}

class CategoryInsight {
  const CategoryInsight({
    required this.share,
    required this.listings,
    required this.tiers,
    this.medianRating,
  });

  factory CategoryInsight.fromMap(Map<String, dynamic> m) {
    final tiers = m['tiers'] as Map<String, dynamic>;
    return CategoryInsight(
      share: (m['share_of_listings'] as num).toDouble(),
      listings: (m['listings'] as num).toInt(),
      medianRating: (m['median_trust'] as num?)?.toDouble(),
      tiers: {
        for (final e in tiers.entries)
          e.key: TierStat.fromMap(e.value as Map<String, dynamic>),
      },
    );
  }

  /// 0..1 share of all deduplicated listings.
  final double share;
  final int listings;
  final Map<String, TierStat> tiers;

  /// Median weighted rating of the category's rated listings.
  final double? medianRating;
}

class Insights {
  const Insights({
    required this.generated,
    required this.usdToPhp,
    required this.totalListings,
    required this.categories,
  });

  factory Insights.fromMap(Map<String, dynamic> m) {
    final cats = m['categories'] as Map<String, dynamic>;
    return Insights(
      generated: m['generated'] as String,
      usdToPhp: (m['usd_to_php'] as num).toDouble(),
      totalListings: (m['total_listings'] as num).toInt(),
      categories: {
        for (final e in cats.entries)
          e.key: CategoryInsight.fromMap(e.value as Map<String, dynamic>),
      },
    );
  }

  final String generated;
  final double usdToPhp;
  final int totalListings;
  final Map<String, CategoryInsight> categories;
}
