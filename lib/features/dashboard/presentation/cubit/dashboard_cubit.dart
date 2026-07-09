import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:life_coach/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:life_coach/features/health_data/domain/repositories/health_repository.dart';
import 'package:life_coach/features/recommendations/domain/entities/recommendation_feedback.dart';
import 'package:life_coach/features/recommendations/domain/repositories/feedback_repository.dart';

@injectable
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._health, this._feedback) : super(const DashboardState());

  final HealthRepository _health;
  final FeedbackRepository _feedback;

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading));

    final steps = (await _health.getTodaySteps()).getOrElse((_) => 0);
    final distance = (await _health.getTodayDistance()).getOrElse((_) => 0);
    final sleep = (await _health.getLastNightSleepHours()).toNullable();
    final completed = await _completedToday();

    emit(
      state.copyWith(
        status: DashboardStatus.success,
        steps: steps,
        distanceMeters: distance,
        sleepHours: sleep,
        completedCount: completed,
      ),
    );
  }

  Future<int> _completedToday() async {
    final events = await _feedback.getAll();
    final now = DateTime.now();
    return events
        .where(
          (e) =>
              e.feedback == RecommendationFeedback.done &&
              e.at.year == now.year &&
              e.at.month == now.month &&
              e.at.day == now.day,
        )
        .length;
  }
}
