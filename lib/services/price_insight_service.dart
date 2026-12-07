import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/price_insight.dart';

class PriceInsightService {
  static const String _assetPath = 'assets/data/pasa_price_insights.json';

  Future<PriceInsightDataset>? _cachedDataset;

  Future<PriceInsightDataset> loadDataset() async {
    try {
      return await (_cachedDataset ??= _loadFromAsset());
    } catch (_) {
      _cachedDataset = null;
      rethrow;
    }
  }

  Future<PriceInsightDataset> _loadFromAsset() async {
    final rawJson = await rootBundle.loadString(_assetPath);

    final data = jsonDecode(rawJson) as Map<String, dynamic>;

    return PriceInsightDataset.fromJson(data);
  }

  Future<List<PriceInsight>> loadInsights() async {
    final dataset = await loadDataset();
    return dataset.products;
  }

  Future<PriceInsight?> findByProductType(String productType) async {
    final insights = await loadInsights();
    final query = productType.trim().toLowerCase();

    for (final insight in insights) {
      if (insight.productType.toLowerCase() == query) {
        return insight;
      }
    }

    return null;
  }
}

final priceInsightService = PriceInsightService();
