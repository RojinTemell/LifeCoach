import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_coach/core/di/injection.dart';
import 'package:life_coach/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:life_coach/features/dashboard/presentation/cubit/dashboard_state.dart';

final class SummarySection extends StatelessWidget {
  const SummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<DashboardCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const _SummaryContent(),
    );
  }
}

final class _SummaryContent extends StatelessWidget {
  const _SummaryContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.status != DashboardStatus.success) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatTile(
                    icon: Icons.directions_walk,
                    label: 'Adım',
                    value: '${state.steps}',
                  ),
                  _StatTile(
                    icon: Icons.straighten,
                    label: 'Mesafe',
                    value:
                        //ignore this time lines
                        // ignore: lines_longer_than_80_chars
                        '${(state.distanceMeters / 1000).toStringAsFixed(1)} km',
                  ),
                  _StatTile(
                    icon: Icons.bedtime,
                    label: 'Uyku',
                    value: state.sleepHours == null
                        ? '—'
                        : '${state.sleepHours!.toStringAsFixed(1)} sa',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Bugün ${state.completedCount} öneri tamamladın 🎉',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
