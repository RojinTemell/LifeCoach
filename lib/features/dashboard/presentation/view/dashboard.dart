import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:life_coach/app/router/app_routes.dart';
import 'package:life_coach/core/di/injection.dart';
import 'package:life_coach/core/services/notifications/notification_service.dart';
import 'package:life_coach/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:life_coach/features/recommendations/presentation/view/recommendation_view.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        //Bu fonksiyonun Future döndürdüğünü biliyo ve onu bilerek beklemiyo
        final cubit = getIt<DashboardCubit>();
        unawaited(cubit.loadToday());
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bugün'),
          actions: [
            // TEMP: Gün 27'de öneriden bildirim ile değişecek
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () async {
                final notifications = getIt<NotificationService>();
                await notifications.requestPermission();
                await notifications.show(
                  id: 0,
                  title: 'Merhaba! 👋',
                  body: 'Bildirimler çalışıyor 🎉',
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        body: const RecommendationView(),
      ),
    );
  }
}
