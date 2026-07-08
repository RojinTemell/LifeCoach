import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:life_coach/app/app.dart';
import 'package:life_coach/app/router/app_router.dart';
import 'package:life_coach/core/di/injection.dart';
import 'package:life_coach/core/error/failures.dart';
import 'package:life_coach/core/services/notifications/notification_service.dart';
import 'package:life_coach/features/health_data/domain/repositories/health_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Platform sınırındaki servisleri fake'liyoruz (health plugin + notification

class _FakeHealthRepo implements HealthRepository {
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<Either<Failure, int>> getTodaySteps() async => const Right(300);
  @override
  Future<Either<Failure, double>> getTodayDistance() async => const Right(200);
  @override
  Future<Either<Failure, double>> getLastNightSleepHours() async =>
      const Right(7);
}

class _FakeNotifications implements NotificationService {
  @override
  Future<void> init({void Function(String?)? onNotificationTap}) async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {}
  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {}
  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    String? payload,
  }) async {}
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> cancelAll() async {}
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({}); // shared_prefs test-mock
    await getIt.reset();
    await configureDependencies(); // gerçek DI (lazy, plugin çağırmaz)
    getIt.allowReassignment = true;
    // Platform-bağımlı servisleri fake ile değiştir
    getIt
      ..unregister<HealthRepository>()
      ..registerLazySingleton<HealthRepository>(_FakeHealthRepo.new)
      ..unregister<NotificationService>()
      ..registerLazySingleton<NotificationService>(_FakeNotifications.new);
  });

  testWidgets('onboarding: hedef + profil → dashboard açılır', (tester) async {
    OnboardingGate.isComplete = false; // ilk açılış → onboarding

    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    // 1) Onboarding ekranı
    expect(find.text('Hoş geldin! 👋'), findsOneWidget);

    // 2) Hedef seç
    await tester.tap(find.text('Daha çok hareket'));
    await tester.pumpAndSettle();

    // 3) Profil formu
    expect(find.text('Profil'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '30'); // yaş
    await tester.enterText(find.byType(TextFormField).at(1), '175'); // boy
    await tester.enterText(find.byType(TextFormField).at(2), '70'); // kilo
    await tester.tap(find.text('Devam et'));
    await tester.pumpAndSettle();

    // 4) Dashboard açıldı (öneri akışı çalıştı, health fake'ten beslendi)
    expect(find.text('Bugün'), findsOneWidget);
  });
}
