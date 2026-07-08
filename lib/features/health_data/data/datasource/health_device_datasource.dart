import 'dart:io';

import 'package:health/health.dart';
import 'package:injectable/injectable.dart';

abstract interface class HealthDeviceDataSource {
  Future<bool> requestPermissions();
  Future<int> getTodaySteps();
  Future<double> getTodayDistance();
  Future<double> getLastNightSleep();
}

@LazySingleton(as: HealthDeviceDataSource)
class HealthDeviceDataSourceImpl implements HealthDeviceDataSource {
  HealthDeviceDataSourceImpl(this._health);

  final Health _health;
  Future<bool>? _readyFuture;

  HealthDataType get _sleepType => Platform.isAndroid
      ? HealthDataType.SLEEP_SESSION
      : HealthDataType.SLEEP_ASLEEP;

  HealthDataType get _distanceType => Platform.isAndroid
      ? HealthDataType.DISTANCE_DELTA
      : HealthDataType.DISTANCE_WALKING_RUNNING;

  List<HealthDataType> get _types => [
    HealthDataType.STEPS,
    _distanceType,
    _sleepType,
  ];

  List<HealthDataAccess> get _permissions =>
      _types.map((_) => HealthDataAccess.READ).toList();

  Future<bool> _ensureReady() => _readyFuture ??= _initialize();

  Future<bool> _initialize() async {
    await _health.configure();
    return _health.requestAuthorization(_types, permissions: _permissions);
  }

  @override
  Future<bool> requestPermissions() => _ensureReady();

  @override
  Future<int> getTodaySteps() async {
    await _ensureReady();
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final steps = await _health.getTotalStepsInInterval(midnight, now);
    return steps ?? 0;
  }

  @override
  Future<double> getTodayDistance() async {
    await _ensureReady();
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final points = await _health.getHealthDataFromTypes(
      types: [_distanceType],
      startTime: midnight,
      endTime: now,
    );
    var meters = 0.0;
    for (final p in points) {
      final v = p.value;
      if (v is NumericHealthValue) {
        meters += v.numericValue.toDouble();
      }
    }
    return meters;
  }

  @override
  Future<double> getLastNightSleep() async {
    await _ensureReady();
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day - 1,
      18,
    ); // dün 18:00'den
    final points = await _health.getHealthDataFromTypes(
      types: [_sleepType],
      startTime: start,
      endTime: now,
    );
    var minutes = 0.0;
    for (final p in points) {
      minutes += p.dateTo.difference(p.dateFrom).inMinutes;
    }
    return minutes / 60.0; // saat cinsinden
  }
}
