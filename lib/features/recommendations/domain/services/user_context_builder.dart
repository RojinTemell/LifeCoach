import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:life_coach/core/error/failures.dart';
import 'package:life_coach/features/health_data/domain/repositories/health_repository.dart';
import 'package:life_coach/features/onboarding/domain/entities/user_profile.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_context.dart';
import 'package:life_coach/features/recommendations/domain/entities/user_goal.dart';

@injectable
class UserContextBuilder {
  UserContextBuilder(this._healthRepository);

  final HealthRepository _healthRepository;
  Future<Either<Failure, UserContext>> build({
    required UserGoal goal,
    DateTime? now,
    UserProfile? profile,
  }) async {
    final steps = await _healthRepository.getTodaySteps();
    final distance = await _healthRepository.getTodayDistance();
    final sleep = await _healthRepository.getLastNightSleepHours();
    final sleepHours = sleep.toNullable();

    return steps.flatMap(
      (s) => distance.map(
        (d) => UserContext(
          timestamp: now ?? DateTime.now(),
          steps: s,
          distanceMeters: d,
          goal: goal,
          profile: profile,
          sleepHours: sleepHours,
        ),
      ),
    );
  }
}
