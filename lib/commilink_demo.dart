// Opens Market Insights directly, without Supabase sign-in.
//   flutter run -t lib/commilink_demo.dart
import 'package:flutter/material.dart';

import 'screens/market_insights_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const MarketInsightsDemoApp());

class MarketInsightsDemoApp extends StatelessWidget {
  const MarketInsightsDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CommiLink Market Insights',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MarketInsightsScreen(),
    );
  }
}
