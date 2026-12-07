import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/price_insight.dart';
import '../../services/price_insight_service.dart';
import '../../shared/widgets/content_width.dart';

class PriceInsightsScreen extends StatelessWidget {
  final Future<PriceInsightDataset> Function()? datasetLoader;

  const PriceInsightsScreen({super.key, this.datasetLoader});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Retail Price Insights')),
      body: SafeArea(child: PriceInsightsTab(datasetLoader: datasetLoader)),
    );
  }
}

class PriceInsightsTab extends StatefulWidget {
  final Future<PriceInsightDataset> Function()? datasetLoader;

  const PriceInsightsTab({super.key, this.datasetLoader});

  @override
  State<PriceInsightsTab> createState() => _PriceInsightsTabState();
}

class _PriceInsightsTabState extends State<PriceInsightsTab> {
  late Future<PriceInsightDataset> _insightsFuture;
  String? _selectedProduct;

  @override
  void initState() {
    super.initState();
    _insightsFuture =
        (widget.datasetLoader ?? priceInsightService.loadDataset)();
  }

  void _retry() {
    setState(() {
      _insightsFuture =
          (widget.datasetLoader ?? priceInsightService.loadDataset)();
    });
  }

  String _money(double value) {
    return '\$${value.toStringAsFixed(2)}';
  }

  String _percent(double value) {
    return '${value.toStringAsFixed(2)}%';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PriceInsightDataset>(
      future: _insightsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 12),
                const Text('Unable to load price insights.'),
                const SizedBox(height: 12),
                FilledButton(onPressed: _retry, child: const Text('Retry')),
              ],
            ),
          );
        }

        final dataset = snapshot.data;
        final insights = dataset?.products ?? <PriceInsight>[];

        if (insights.isEmpty) {
          return const Center(child: Text('No price insights available.'));
        }

        final selected = insights.firstWhere(
          (item) => item.productType == _selectedProduct,
          orElse: () => insights.first,
        );

        return ContentWidth(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: selected.productType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Product type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final item in insights)
                    DropdownMenuItem(
                      value: item.productType,
                      child: Text(item.productType),
                    ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedProduct = value;
                  });
                },
              ),

              const SizedBox(height: 20),
              _buildPriceCard(context, selected),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _metricCard(
                      context,
                      'Supporting records',
                      '${selected.recordCount}',
                      Icons.dataset_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _metricCard(
                      context,
                      'Verified records',
                      '${selected.verifiedCount}',
                      Icons.fact_check_outlined,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              _buildStatistics(context, selected),

              const SizedBox(height: 16),
              _buildValidation(context, selected, dataset!),

              const SizedBox(height: 16),
              _buildAbout(context, selected),
              const SizedBox(height: 16),
              _buildDatasetSummary(context, dataset),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.teal,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.insights, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Retail Price Insights',
                style: text.headlineSmall?.copyWith(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Explore historical school item prices.',
                style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.12)),
      ),
      child: child,
    );
  }

  Widget _buildPriceCard(BuildContext context, PriceInsight insight) {
    final text = Theme.of(context).textTheme;

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Median retail listing price',
            style: TextStyle(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 8),
          Text(
            _money(insight.typicalReference),
            style: text.displaySmall?.copyWith(
              color: AppColors.teal,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${insight.currency} · Not a local selling price recommendation',
            style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            'Middle 50% of listing prices',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),

          _QuartileRange(
            q1: insight.lowerReference,
            median: insight.typicalReference,
            q3: insight.upperReference,
          ),

          const SizedBox(height: 12),
          Text(
            'The interquartile range describes the middle '
            '50% of historical listing prices. It is not '
            'a recommended selling price.',
            style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _metricCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.teal),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: AppColors.teal, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: AppColors.inkMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.inkMuted),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: AppColors.teal, fontWeight: FontWeight.w800),
    );
  }

  Widget _buildStatistics(BuildContext context, PriceInsight insight) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(context, 'Descriptive statistics'),
          const SizedBox(height: 8),
          _statRow('Mean', _money(insight.mean)),
          _statRow('Median', _money(insight.typicalReference)),
          _statRow('First quartile (Q1)', _money(insight.lowerReference)),
          _statRow('Third quartile (Q3)', _money(insight.upperReference)),
          _statRow('Standard deviation', _money(insight.standardDeviation)),
          _statRow('Interquartile range', _money(insight.iqr)),
          _statRow(
            'Coefficient of variation',
            _percent(insight.coefficientOfVariation),
          ),
        ],
      ),
    );
  }

  Widget _buildValidation(
    BuildContext context,
    PriceInsight insight,
    PriceInsightDataset dataset,
  ) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(context, 'Data quality and validation'),
          const SizedBox(height: 8),
          _statRow('Full dataset median', _money(insight.typicalReference)),
          _statRow('Verified subset median', _money(insight.verifiedMedian)),
          _statRow(
            'Median difference',
            _percent(insight.medianDifferencePercent),
          ),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Display eligibility criteria',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '• At least ${dataset.minimumVerifiedCount} human-verified records\n'
            '• Median difference of ${dataset.maximumMedianDifferencePercent}% or less',
            style: TextStyle(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.check_circle_outline, color: AppColors.teal),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Meets project display criteria',
                  style: TextStyle(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'These criteria are project-defined quality '
            'checks, not a statistical confidence guarantee. '
            'The verified subset overlaps the full dataset.',
            style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildDatasetSummary(
    BuildContext context,
    PriceInsightDataset dataset,
  ) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(context, 'About this analysis'),
          const SizedBox(height: 12),
          _statRow('Analyzed records', '${dataset.totalAnalyticalRecords}'),
          _statRow(
            'Analyzed product types',
            '${dataset.totalAnalyzedProductTypes}',
          ),
          _statRow('App-supporting records', '${dataset.appSupportingRecords}'),
          _statRow(
            'Verified supporting records',
            '${dataset.appVerifiedRecords}',
          ),
          _statRow(
            'Available product types',
            '${dataset.appDisplayProductTypes}',
          ),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Statistical method',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(dataset.method),
          const SizedBox(height: 12),
          const Text(
            'Only product types meeting the project-defined '
            'display eligibility criteria are shown. These '
            'results describe the curated dataset, not the '
            'entire school supplies market.',
            style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildAbout(BuildContext context, PriceInsight insight) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.teal),
              const SizedBox(width: 8),
              _sectionTitle(context, 'About this data'),
            ],
          ),
          const SizedBox(height: 12),
          _statRow('Currency', insight.currency),
          const SizedBox(height: 8),
          const Text(
            'Data source',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(insight.dataSource),
          const SizedBox(height: 12),
          const Text(
            'Price basis',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(insight.priceBasis),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            insight.disclaimer,
            style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _QuartileRange extends StatelessWidget {
  final double q1;
  final double median;
  final double q3;

  const _QuartileRange({
    required this.q1,
    required this.median,
    required this.q3,
  });

  String _money(double value) {
    return '\$${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final range = q3 - q1;

    final position = range > 0
        ? ((median - q1) / range).clamp(0.0, 1.0).toDouble()
        : 0.5;

    return Column(
      children: [
        Text(
          'Median: ${_money(median)}',
          style: const TextStyle(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          label:
              'First quartile ${_money(q1)}, '
              'median ${_money(median)}, '
              'third quartile ${_money(q3)}',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final usableWidth = width > 18 ? width - 18 : 0.0;

              return SizedBox(
                height: 24,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned(
                      left: 9,
                      right: 9,
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 9,
                      child: Container(
                        width: usableWidth * position,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.teal,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Positioned(
                      left: usableWidth * position,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.marigold,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _money(q1),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Text(
                  'Q1 · 25th percentile',
                  style: TextStyle(fontSize: 11, color: AppColors.inkMuted),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _money(q3),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Text(
                  'Q3 · 75th percentile',
                  style: TextStyle(fontSize: 11, color: AppColors.inkMuted),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
