import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:life_coach/core/error/failures.dart';
import 'package:life_coach/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:life_coach/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:life_coach/features/health_data/domain/repositories/health_repository.dart';
import 'package:life_coach/features/recommendations/domain/entities/feedback_event.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_feedback.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_type.dart';
import 'package:life_coach/features/recommendations/domain/repositories/feedback_repository.dart';

class _FakeHealthRepo implements HealthRepository {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<Either<Failure, int>> getTodaySteps() async => const Right(500);

  @override
  Future<Either<Failure, double>> getTodayDistance() async => const Right(0);
  @override
  Future<Either<Failure, double>> getLastNightSleepHours() async =>
      const Right(7);
}

class _FakeFeedbackRepo implements FeedbackRepository {
  @override
  Future<void> record({
    required RecommendationType type,
    required RecommendationFeedback feedback,
    required DateTime at,
  }) async {}
  @override
  Future<List<FeedbackEvent>> getAll() async => [];
  @override
  Future<Set<RecommendationType>> suppressedTypes() async => {};
}

void main() {
  test('load: özet yüklenir (success)', () async {
    final cubit = DashboardCubit(_FakeHealthRepo(), _FakeFeedbackRepo());
    await cubit.load();
    expect(cubit.state.status, DashboardStatus.success);
    expect(cubit.state.steps, 500);
  });
}
