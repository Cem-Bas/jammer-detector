import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/event_log_provider.dart';
import '../widgets/history/event_filter_bar.dart';
import '../widgets/history/event_list_tile.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventLogProvider);
    final filter = ref.watch(eventFilterTypeProvider);

    final filtered = filter == null
        ? events
        : events.where((e) => e.type == filter).toList();

    return Column(
      children: [
        const EventFilterBar(),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history, size: 48, color: Colors.white24),
                      SizedBox(height: 12),
                      Text(
                        'No jam events recorded',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (context, index) =>
                      EventListTile(event: filtered[index]),
                ),
        ),
      ],
    );
  }
}
