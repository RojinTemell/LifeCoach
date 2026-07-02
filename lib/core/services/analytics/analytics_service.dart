import 'package:life_coach/core/services/analytics/analytics_event.dart';

// Kasıtlı seam: DI ile takılır, Gün 47'de FirebaseAnalyticsService ile değişir.
// ignore: one_member_abstracts
abstract interface class AnalyticsService {
  Future<void> log(AnalyticsEvent event);
}
