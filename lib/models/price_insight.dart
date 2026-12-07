class PriceInsight {
  final String productType;
  final int recordCount;
  final int verifiedCount;

  final double lowerReference;
  final double typicalReference;
  final double upperReference;

  final double mean;
  final double standardDeviation;
  final double iqr;
  final double coefficientOfVariation;

  final double verifiedMedian;
  final double medianDifferencePercent;

  final String medianStability;
  final bool appDisplayEligible;

  final String currency;
  final String dataSource;
  final String priceBasis;
  final String disclaimer;

  const PriceInsight({
    required this.productType,
    required this.recordCount,
    required this.verifiedCount,
    required this.lowerReference,
    required this.typicalReference,
    required this.upperReference,
    required this.mean,
    required this.standardDeviation,
    required this.iqr,
    required this.coefficientOfVariation,
    required this.verifiedMedian,
    required this.medianDifferencePercent,
    required this.medianStability,
    required this.appDisplayEligible,
    required this.currency,
    required this.dataSource,
    required this.priceBasis,
    required this.disclaimer,
  });

  factory PriceInsight.fromJson(Map<String, dynamic> json) {
    return PriceInsight(
      productType: json['product_type'] as String,
      recordCount: (json['record_count'] as num).toInt(),
      verifiedCount: (json['verified_count'] as num).toInt(),

      lowerReference: (json['lower_reference_usd'] as num).toDouble(),
      typicalReference: (json['typical_reference_usd'] as num).toDouble(),
      upperReference: (json['upper_reference_usd'] as num).toDouble(),

      mean: (json['mean'] as num).toDouble(),
      standardDeviation: (json['standard_deviation'] as num).toDouble(),
      iqr: (json['iqr'] as num).toDouble(),
      coefficientOfVariation: (json['coefficient_of_variation'] as num)
          .toDouble(),

      verifiedMedian: (json['verified_median'] as num).toDouble(),
      medianDifferencePercent: (json['absolute_difference_percent'] as num)
          .toDouble(),

      medianStability: json['median_stability'] as String,
      appDisplayEligible: json['app_display_eligible'] as bool,

      currency: json['currency'] as String,
      dataSource: json['data_source'] as String,
      priceBasis: json['price_basis'] as String,
      disclaimer: json['disclaimer'] as String,
    );
  }
}

class PriceInsightDataset {
  final String dataset;
  final String sourceCategory;
  final String currency;
  final String method;

  final int totalAnalyticalRecords;
  final int totalAnalyzedProductTypes;

  final int minimumVerifiedCount;
  final double maximumMedianDifferencePercent;

  final List<PriceInsight> products;

  const PriceInsightDataset({
    required this.dataset,
    required this.sourceCategory,
    required this.currency,
    required this.method,
    required this.totalAnalyticalRecords,
    required this.totalAnalyzedProductTypes,
    required this.minimumVerifiedCount,
    required this.maximumMedianDifferencePercent,
    required this.products,
  });

  int get appDisplayProductTypes => products.length;

  int get appSupportingRecords =>
      products.fold(0, (total, item) => total + item.recordCount);

  int get appVerifiedRecords =>
      products.fold(0, (total, item) => total + item.verifiedCount);

  factory PriceInsightDataset.fromJson(Map<String, dynamic> json) {
    final criteria = json['display_criteria'] as Map<String, dynamic>;

    final products = (json['products'] as List<dynamic>)
        .map((item) => PriceInsight.fromJson(item as Map<String, dynamic>))
        .where((item) => item.appDisplayEligible)
        .toList();

    products.sort((a, b) => a.productType.compareTo(b.productType));

    return PriceInsightDataset(
      dataset: json['dataset'] as String,
      sourceCategory: json['source_category'] as String,
      currency: json['currency'] as String,
      method: json['method'] as String,
      totalAnalyticalRecords: (json['total_analytical_records'] as num).toInt(),
      totalAnalyzedProductTypes: (json['total_analyzed_product_types'] as num)
          .toInt(),
      minimumVerifiedCount: (criteria['minimum_verified_count'] as num).toInt(),
      maximumMedianDifferencePercent:
          (criteria['maximum_median_difference_percent'] as num).toDouble(),
      products: List<PriceInsight>.unmodifiable(products),
    );
  }
}
