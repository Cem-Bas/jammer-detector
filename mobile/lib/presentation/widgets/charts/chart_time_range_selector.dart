import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/providers/rssi_history_provider.dart';

class ChartTimeRangeSelector extends ConsumerWidget {
  const ChartTimeRangeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(chartTimeRangeProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(AppConstants.chartTimeRanges.length, (i) {
        final range = AppConstants.chartTimeRanges[i];
        final label = AppConstants.chartTimeRangeLabels[i];
        final isSelected = selected == range;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) {
              ref.read(chartTimeRangeProvider.notifier).state = range;
            },
            visualDensity: VisualDensity.compact,
            labelStyle: TextStyle(fontSize: 12, color: isSelected ? Colors.black : Colors.white70),
          ),
        );
      }),
    );
  }
}
