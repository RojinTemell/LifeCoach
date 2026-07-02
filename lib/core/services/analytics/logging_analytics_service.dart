import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:life_coach/core/services/analytics/analytics_event.dart';
import 'package:life_coach/core/services/analytics/analytics_service.dart';

@LazySingleton(as: AnalyticsService)
class LoggingAnalyticsService implements AnalyticsService {
  @override
  Future<void> log(AnalyticsEvent event) async {
    debugPrint('📊 ANALYTICS: ${event.name} ${event.parameters}');
  }
}
