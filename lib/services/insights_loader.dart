import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/market_insights.dart';

Future<Insights> loadInsights() async {
  final text = await rootBundle.loadString('ds/data/processed/insights.json');
  return Insights.fromMap(jsonDecode(text) as Map<String, dynamic>);
}
