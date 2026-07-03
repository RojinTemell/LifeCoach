import 'package:injectable/injectable.dart';
import 'package:life_coach/features/recommendations/domain/engine/rule.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_type.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_context.dart';

@lazySingleton
class BreakStretchRule implements Rule {
  static const _workStartHour = 9;
  static const _workEndHour = 18;
  @override
  bool isApplicable(UserContext context) {
    final hour = context.timestamp.hour;
    return hour >= _workStartHour && hour <= _workEndHour;
  }

  static const _messages = [
    'Kısa bir esneme molası kaslarını rahatlatır 🧘',
    'Bir dakikanı ayır: omuzlarını gevşet, derin bir nefes al.',
    'Mola zamanı — biraz esne, gözlerini dinlendir.',
  ];
  @override
  Recommendation build(UserContext context) {
    return Recommendation(
      type: RecommendationType.breakStretch,
      message: _messages[context.timestamp.day % _messages.length],
      priority: 2,
    );
  }
}
