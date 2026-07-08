import 'package:injectable/injectable.dart';
import 'package:life_coach/features/recommendations/domain/engine/rule.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_type.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_context.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_goal.dart';

@lazySingleton
class SleepPrepRule implements Rule {
  static const _eveningHour = 22;
  static const _earlyEveningHour = 21;

  @override
  bool isApplicable(UserContext context) {
    final hour = context.timestamp.hour;
    final wantsBetterSleep = context.goal == UserGoal.betterSleep;
    return hour >= _eveningHour ||
        (wantsBetterSleep && hour >= _earlyEveningHour);
  }

  static const _messages = [
    'Akşam oldu. Ekranı azaltıp uykuya hazırlanmak iyi gelebilir 🌙',
    'Gün bitiyor — telefonu bir kenara bırakıp rahatlamaya ne dersin?',
    'Uyku kaliten için ekranı azaltma vakti yaklaşıyor.',
  ];
  @override
  Recommendation build(UserContext context) {
    final poorSleep = (context.sleepHours ?? 8) < 6;
    final priority = (context.goal == UserGoal.betterSleep || poorSleep)
        ? 5
        : 3;
    final message = poorSleep
        ? 'Dün gece az uyumuşsun 😴 Bu akşam erken yatmaya ne dersin?'
        : _messages[context.timestamp.day % _messages.length];
    return Recommendation(
      type: RecommendationType.sleepPrep,
      message: message,
      priority: priority,
    );
  }
}
