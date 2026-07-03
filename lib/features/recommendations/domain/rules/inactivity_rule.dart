import 'package:injectable/injectable.dart';
import 'package:life_coach/features/recommendations/domain/engine/rule.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_type.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_context.dart';

@lazySingleton
class InactivityRule implements Rule {
  static const _activeStartHour = 8;
  static const _activeEndHour = 22;
  static const _lowStepThreshold = 2000;

  static const _messages = [
    'Bir süredir hareketsizsin. Kısa bir yürüyüş enerjini toplar 🚶',
    'Biraz kıpırdamaya ne dersin? 10 dakikalık yürüyüş bile fark yaratır.',
    'Masadan kalkma vakti — kısa bir tur at, kafan açılsın.',
  ];

  @override
  Recommendation build(UserContext context) {
    return Recommendation(
      type: RecommendationType.movement,
      message: _messages[context.timestamp.day % _messages.length],
      priority: 3,
    );
  }

  @override
  bool isApplicable(UserContext context) {
    final hour = context.timestamp.hour;
    final isActiveHour = hour >= _activeStartHour && hour < _activeEndHour;
    return isActiveHour && context.steps < _lowStepThreshold;
  }
}
