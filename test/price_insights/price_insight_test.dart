import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/models/price_insight.dart';
import 'package:pasa/services/price_insight_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, dynamic> rawData;
  late PriceInsightDataset dataset;

  setUpAll(() {
    final file = File('assets/data/pasa_price_insights.json');

    rawData = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    dataset = PriceInsightDataset.fromJson(rawData);
  });

  group('Dataset metadata tests', () {
    test('Correct dataset source', () {
      expect(dataset.dataset, 'Amazon Reviews 2023');
      expect(dataset.sourceCategory, 'Office Products');
    });

    test('Correct currency', () {
      expect(dataset.currency, 'USD');
    });

    test('Correct statistical method', () {
      expect(dataset.method, 'Median and interquartile range');
    });

    test('Correct total analytical records', () {
      expect(dataset.totalAnalyticalRecords, 2719);
    });

    test('Correct analyzed product count', () {
      expect(dataset.totalAnalyzedProductTypes, 10);
    });

    test('Correct displayed product count', () {
      expect(dataset.appDisplayProductTypes, 4);
    });

    test('Correct supporting record count', () {
      expect(dataset.appSupportingRecords, 842);
    });

    test('Correct verified supporting record count', () {
      expect(dataset.appVerifiedRecords, 181);
    });

    test('Correct display eligibility thresholds', () {
      expect(dataset.minimumVerifiedCount, 30);
      expect(dataset.maximumMedianDifferencePercent, 10);
    });
  });

  group('Product model tests', () {
    test('All expected product types are available', () {
      final names = dataset.products.map((item) => item.productType).toList();

      expect(names, [
        'Graphing Calculator',
        'Mechanical Pencil',
        'Pencil Case',
        'Scientific Calculator',
      ]);
    });

    test('Scientific Calculator statistics are parsed correctly', () {
      final item = dataset.products.firstWhere(
        (item) => item.productType == 'Scientific Calculator',
      );

      expect(item.recordCount, 100);
      expect(item.verifiedCount, 53);
      expect(item.lowerReference, 15.02);
      expect(item.typicalReference, 20.45);
      expect(item.upperReference, 29.24);
      expect(item.mean, 22.90);
      expect(item.standardDeviation, 10.81);
      expect(item.iqr, 14.22);
      expect(item.coefficientOfVariation, 47.19);
      expect(item.verifiedMedian, 19.98);
      expect(item.medianDifferencePercent, 2.30);
    });

    test('Correct median for every displayed product', () {
      final expected = {
        'Graphing Calculator': 99.99,
        'Mechanical Pencil': 9.99,
        'Pencil Case': 11.99,
        'Scientific Calculator': 20.45,
      };

      for (final item in dataset.products) {
        expect(
          item.typicalReference,
          expected[item.productType],
          reason: item.productType,
        );
      }
    });

    test('Ineligible products are excluded', () {
      final products = (rawData['products'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      products.first['app_display_eligible'] = false;

      final modified = {...rawData, 'products': products};

      final filtered = PriceInsightDataset.fromJson(modified);

      expect(filtered.appDisplayProductTypes, 3);

      expect(
        filtered.products.any(
          (item) => item.productType == products.first['product_type'],
        ),
        isFalse,
      );
    });

    test('Product collection cannot be modified', () {
      expect(() => dataset.products.clear(), throwsUnsupportedError);
    });
  });

  group('Statistical consistency tests', () {
    test('Quartiles are in the correct order', () {
      for (final item in dataset.products) {
        expect(item.lowerReference, lessThanOrEqualTo(item.typicalReference));

        expect(item.typicalReference, lessThanOrEqualTo(item.upperReference));
      }
    });

    test('Interquartile range is consistent', () {
      for (final item in dataset.products) {
        expect(
          item.iqr,
          closeTo(item.upperReference - item.lowerReference, 0.02),
          reason: item.productType,
        );
      }
    });

    test('All reference prices are positive and finite', () {
      for (final item in dataset.products) {
        final prices = [
          item.lowerReference,
          item.typicalReference,
          item.upperReference,
          item.mean,
          item.verifiedMedian,
        ];

        for (final price in prices) {
          expect(price.isFinite, isTrue);
          expect(price, greaterThan(0));
        }
      }
    });

    test('Standard deviations are nonnegative and finite', () {
      for (final item in dataset.products) {
        expect(item.standardDeviation.isFinite, isTrue);
        expect(item.standardDeviation, greaterThanOrEqualTo(0));
      }
    });

    test('Verified counts do not exceed supporting counts', () {
      for (final item in dataset.products) {
        expect(item.recordCount, greaterThan(0));

        expect(item.verifiedCount, lessThanOrEqualTo(item.recordCount));
      }
    });

    test('All displayed products meet eligibility criteria', () {
      for (final item in dataset.products) {
        expect(item.appDisplayEligible, isTrue);

        expect(
          item.verifiedCount,
          greaterThanOrEqualTo(dataset.minimumVerifiedCount),
        );

        expect(
          item.medianDifferencePercent,
          lessThanOrEqualTo(dataset.maximumMedianDifferencePercent),
        );
      }
    });

    test('Median differences are statistically consistent', () {
      for (final item in dataset.products) {
        final calculated =
            ((item.typicalReference - item.verifiedMedian).abs() /
                item.typicalReference) *
            100;

        expect(
          item.medianDifferencePercent,
          closeTo(calculated, 0.15),
          reason: item.productType,
        );
      }
    });

    test('Historical price limitations are disclosed', () {
      for (final item in dataset.products) {
        expect(item.currency, 'USD');
        expect(item.disclaimer, contains('Historical'));
        expect(item.disclaimer, contains('Philippine'));
        expect(item.disclaimer, contains('secondhand'));
      }
    });
  });

  group('Price Insight Service tests', () {
    late PriceInsightService service;

    setUp(() {
      service = PriceInsightService();
    });

    test('Loads dataset from registered Flutter asset', () async {
      final result = await service.loadDataset();

      expect(result.totalAnalyticalRecords, 2719);
      expect(result.products.length, 4);
    });

    test('Returns all eligible price insights', () async {
      final result = await service.loadInsights();

      expect(result.length, 4);
      expect(result.every((item) => item.appDisplayEligible), isTrue);
    });

    test('Finds product by exact name', () async {
      final result = await service.findByProductType('Scientific Calculator');

      expect(result, isNotNull);
      expect(result!.typicalReference, 20.45);
    });

    test('Product lookup is case insensitive', () async {
      final result = await service.findByProductType('scientific calculator');

      expect(result, isNotNull);
    });

    test('Product lookup ignores surrounding spaces', () async {
      final result = await service.findByProductType('  Pencil Case  ');

      expect(result, isNotNull);
      expect(result!.typicalReference, 11.99);
    });

    test('Unknown product returns null', () async {
      final result = await service.findByProductType('Unknown Product');

      expect(result, isNull);
    });

    test('Empty product query returns null', () async {
      final result = await service.findByProductType('');

      expect(result, isNull);
    });

    test('Dataset is cached after loading', () async {
      final first = await service.loadDataset();
      final second = await service.loadDataset();

      expect(identical(first, second), isTrue);
    });
  });
}
