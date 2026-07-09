import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:life_coach/app/router/app_routes.dart';
import 'package:life_coach/features/dashboard/presentation/widgets/summary_section.dart';
import 'package:life_coach/features/recommendations/presentation/view/recommendation_view.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bugün'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: const Column(
        children: [
          SummarySection(), // ← özet üstte
          Expanded(child: RecommendationView()), // ← öneriler altta
        ],
      ),
    );
  }
}
