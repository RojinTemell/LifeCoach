import 'package:equatable/equatable.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.steps = 0,
    this.distanceMeters = 0,
    this.sleepHours,
    this.completedCount = 0,
  });

  final DashboardStatus status;
  final int steps;
  final double distanceMeters;
  final double? sleepHours;
  final int completedCount;

  DashboardState copyWith({
    DashboardStatus? status,
    int? steps,
    double? distanceMeters,
    double? sleepHours,
    int? completedCount,
  }) {
    return DashboardState(
      status: status ?? this.status,
      steps: steps ?? this.steps,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      sleepHours: sleepHours ?? this.sleepHours,
      completedCount: completedCount ?? this.completedCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    steps,
    distanceMeters,
    sleepHours,
    completedCount,
  ];
}
