import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/providers/event_log_provider.dart';

class EventFilterBar extends ConsumerWidget {
  const EventFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(eventFilterTypeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            selected: filter == null,
            onTap: () =>
                ref.read(eventFilterTypeProvider.notifier).state = null,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Sub-GHz',
            selected: filter == 'subghz',
            onTap: () =>
                ref.read(eventFilterTypeProvider.notifier).state = 'subghz',
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'WiFi',
            selected: filter == 'wifi',
            onTap: () =>
                ref.read(eventFilterTypeProvider.notifier).state = 'wifi',
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
      labelStyle: TextStyle(
        fontSize: 12,
        color: selected ? Colors.black : Colors.white70,
      ),
    );
  }
}
