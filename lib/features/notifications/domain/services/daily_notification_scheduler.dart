import 'package:injectable/injectable.dart';
import 'package:life_coach/app/router/app_routes.dart';
import 'package:life_coach/core/services/notifications/notification_service.dart';
import 'package:life_coach/features/notifications/domain/repositories/notification_preferences_repository.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_type.dart';

@lazySingleton
class DailyNotificationScheduler {
  DailyNotificationScheduler(this._notifications, this._preferences);

  final NotificationService _notifications;
  final NotificationPreferencesRepository _preferences;

  // (saat, dakika, tip, mesaj) — zamana uygun içerik
  static const _slots = <(int, int, RecommendationType, String)>[
    (
      10,
      0,
      RecommendationType.hydration,
      'Güne iyi başla — bir bardak su iç 💧',
    ),
    (
      14,
      0,
      RecommendationType.movement,
      'Hareket vakti — kısa bir yürüyüşe ne dersin? 🚶',
    ),
    (
      16,
      30,
      RecommendationType.breakStretch,
      'Bir esneme molası iyi gelebilir 🧘',
    ),
    (
      21,
      0,
      RecommendationType.sleepPrep,
      'Akşam oldu — ekranı azaltıp rahatlamaya ne dersin? 🌙',
    ),
  ];

  Future<void> reschedule() async {
    for (final (hour, minute, type, message) in _slots) {
      final id = 1000 + type.index; // zamanlanmış id'ler ayrı aralıkta
      if (await _preferences.isEnabled(type)) {
        await _notifications.scheduleDaily(
          id: id,
          title: 'Roni',
          body: message,
          hour: hour,
          minute: minute,
          payload: AppRoutes.dashboard,
        );
      } else {
        await _notifications.cancel(id); // kapalıysa iptal
      }
    }
  }
}
