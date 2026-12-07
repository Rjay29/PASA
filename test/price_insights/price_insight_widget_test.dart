import 'dart:convert';
import 'dart:io';

import 'package:pasa/models/price_insight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/features/price_insights/price_insights_screen.dart';

void main() {
  late PriceInsightDataset dataset;

  setUpAll(() {
    final rawJson = File('assets/data/pasa_price_insights.json')
        .readAsStringSync();

    dataset = PriceInsightDataset.fromJson(
      jsonDecode(rawJson) as Map<String, dynamic>,
    );
  });
  Future<void> openInsights(WidgetTester tester) async {
    tester.view.resetPhysicalSize();
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PriceInsightsScreen(datasetLoader: () async => dataset),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> selectProduct(WidgetTester tester, String product) async {
    final dropdown = find.byType(DropdownButtonFormField<String>);

    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text(product).last);
    await tester.pumpAndSettle();
  }

  group('Retail Price Insights widget tests', () {
    testWidgets('Screen loads successfully', (tester) async {
      await openInsights(tester);

      expect(find.text('Retail Price Insights'), findsWidgets);

      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('All four product options are available', (tester) async {
      await openInsights(tester);

      await tester.tap(find.byType(DropdownButtonFormField<String>));

      await tester.pumpAndSettle();

      expect(find.text('Graphing Calculator'), findsWidgets);
      expect(find.text('Mechanical Pencil'), findsWidgets);
      expect(find.text('Pencil Case'), findsWidgets);
      expect(find.text('Scientific Calculator'), findsWidgets);
    });

    testWidgets('Graphing Calculator median is correct', (tester) async {
      await openInsights(tester);
      await selectProduct(tester, 'Graphing Calculator');

      expect(find.text(r'$99.99'), findsWidgets);
    });

    testWidgets('Scientific Calculator median is correct', (tester) async {
      await openInsights(tester);
      await selectProduct(tester, 'Scientific Calculator');

      expect(find.text(r'$20.45'), findsWidgets);
    });

    testWidgets('Pencil Case median is correct', (tester) async {
      await openInsights(tester);
      await selectProduct(tester, 'Pencil Case');

      expect(find.text(r'$11.99'), findsWidgets);
    });

    testWidgets('Mechanical Pencil median is correct', (tester) async {
      await openInsights(tester);
      await selectProduct(tester, 'Mechanical Pencil');

      expect(find.text(r'$9.99'), findsWidgets);
    });

    testWidgets('Product selection updates quartile values', (tester) async {
      await openInsights(tester);
      await selectProduct(tester, 'Scientific Calculator');

      expect(find.textContaining(r'$15.02'), findsWidgets);

      expect(find.textContaining(r'$29.24'), findsWidgets);
    });

    testWidgets('Currency and price limitation are visible', (tester) async {
      await openInsights(tester);

      expect(find.textContaining('USD'), findsWidgets);

      expect(
        find.textContaining('Not a local selling price recommendation'),
        findsWidgets,
      );
    });

    testWidgets('Overall dataset summary is displayed', (tester) async {
      await openInsights(tester);

      final summary = find.text('About this analysis');

      await tester.scrollUntilVisible(
        summary,
        400,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.pumpAndSettle();

      expect(summary, findsOneWidget);
      expect(find.text('Analyzed records'), findsOneWidget);
      expect(find.text('2719'), findsOneWidget);
      expect(find.text('842'), findsOneWidget);
      expect(find.text('181'), findsOneWidget);
    });

    testWidgets('Statistical method is disclosed', (tester) async {
      await openInsights(tester);

      final method = find.text('Median and interquartile range');

      await tester.scrollUntilVisible(
        method,
        400,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.pumpAndSettle();

      expect(method, findsWidgets);
    });
  });
}
