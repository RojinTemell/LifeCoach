import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:life_coach/core/error/failures.dart';
import 'package:life_coach/core/services/analytics/analytics_event.dart';
import 'package:life_coach/core/services/analytics/analytics_service.dart';
import 'package:life_coach/features/health_data/domain/repositories/health_repository.dart';
import 'package:life_coach/features/notifications/domain/services/recommendation_notifier.dart';
import 'package:life_coach/features/onboarding/domain/entities/user_profile.dart';
import 'package:life_coach/features/onboarding/domain/repositories/user_preferences_repository.dart';
import 'package:life_coach/features/recommendations/domain/engine/recommendation_engine.dart';
import 'package:life_coach/features/recommendations/domain/entities/feedback_event.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_feedback.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_type.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_context.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_goal.dart';
import 'package:life_coach/features/recommendations/domain/repositories/feedback_repository.dart';
import 'package:life_coach/features/recommendations/domain/services/user_context_builder.dart';
import 'package:life_coach/features/recommendations/domain/usecases/generate_recommendations_usecase.dart';
import 'package:life_coach/features/recommendations/domain/usecases/record_feedback_usecase.dart';
import 'package:life_coach/features/recommendations/presentation/cubit/recommendations_cubit.dart';
import 'package:life_coach/features/recommendations/presentation/cubit/recommendations_state.dart';

class _FakeNotifier implements RecommendationNotifier {
  @override
  Future<void> notify(List<Recommendation> recommendations) async {}
}

class _FakeFeedbackRepo implements FeedbackRepository {
  int recordCount = 0;
  @override
  Future<void> record({
    required RecommendationType type,
    required RecommendationFeedback feedback,
    required DateTime at,
  }) async => recordCount++;
  @override
  Future<List<FeedbackEvent>> getAll() async => [];
}

class _FakePrefs implements UserPreferencesRepository {
  @override
  Future<UserGoal?> getGoal() async => UserGoal.moreMovement;
  @override
  Future<void> setGoal(UserGoal goal) async {}
  @override
  Future<UserProfile?> getProfile() async => null;

  @override
  Future<void> setProfile(UserProfile profile) async {}
}

class _FakeHealthRepo implements HealthRepository {
  _FakeHealthRepo({this.fail = false});
  final bool fail;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<Either<Failure, int>> getTodaySteps() async =>
      fail ? const Left(HealthDataFailure()) : const Right(500);
  @override
  Future<Either<Failure, double>> getTodayDistance() async => const Right(0);
}

class _StubEngine implements RecommendationEngine {
  _StubEngine(this.recs);
  final List<Recommendation> recs;
  @override
  Future<List<Recommendation>> generate(UserContext context) async => recs;
}

GenerateRecommendationsUseCase _useCase({
  bool fail = false,
  List<Recommendation> recs = const [],
}) => GenerateRecommendationsUseCase(
  UserContextBuilder(_FakeHealthRepo(fail: fail)),
  _StubEngine(recs),
);

class _FakeAnalytics implements AnalyticsService {
  @override
  Future<void> log(AnalyticsEvent event) async {}
}

RecommendationsCubit _buildCubit({
  bool fail = false,
  List<Recommendation> recs = const [],
}) {
  return RecommendationsCubit(
    _useCase(fail: fail, recs: recs),
    _FakeNotifier(),
    _FakePrefs(),
    RecordFeedbackUseCase(_FakeFeedbackRepo()),
    _FakeAnalytics(),
  );
}

void main() {
  const movementRec = Recommendation(
    type: RecommendationType.movement,
    message: 'yürü',
    priority: 3,
  );

  test('load: başarılıysa success + öneriler', () async {
    final cubit = _buildCubit(recs: const [movementRec]);
    await cubit.load();
    expect(cubit.state.status, RecommendationsStatus.success);
    expect(cubit.state.recommendations.length, 1);
  });
  test('recordFeedback kartı listeden kaldırır', () async {
    final cubit = _buildCubit(recs: const [movementRec]);
    await cubit.load();
    final rec = cubit.state.recommendations.first;
    cubit.recordFeedback(rec, RecommendationFeedback.done);
    expect(cubit.state.recommendations.contains(rec), isFalse);
  });
  test('load: health başarısızsa failure', () async {
    final cubit = _buildCubit(fail: true);
    await cubit.load();

    expect(cubit.state.status, RecommendationsStatus.failure);
  });
}
