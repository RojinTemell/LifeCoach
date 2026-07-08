import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:life_coach/core/error/failures.dart';
import 'package:life_coach/features/onboarding/domain/entities/user_profile.dart';
import 'package:life_coach/features/recommendations/domain/engine/recommendation_engine.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_goal.dart';
import 'package:life_coach/features/recommendations/domain/repositories/feedback_repository.dart';
import 'package:life_coach/features/recommendations/domain/services/user_context_builder.dart';

@lazySingleton
class GenerateRecommendationsUseCase {
  GenerateRecommendationsUseCase(
    this._contextBuilder,
    this._engine,
    this._feedback,
  );

  final UserContextBuilder _contextBuilder;
  final RecommendationEngine _engine;
  final FeedbackRepository _feedback;

  Future<Either<Failure, List<Recommendation>>> call({
    required UserGoal goal,
    UserProfile? profile,
  }) async {
    final contextResult = await _contextBuilder.build(
      goal: goal,
      profile: profile,
    );

    return contextResult.fold(
      (failure) async => Left(failure),
      (context) async {
        final recs = await _engine.generate(context);
        final suppressed = await _feedback.suppressedTypes();
        final filtered = recs
            .where((r) => !suppressed.contains(r.type))
            .toList();
        return Right(filtered);
      },
    );
  }
}
