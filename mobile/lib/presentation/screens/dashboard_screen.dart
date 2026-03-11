import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/scan_data_provider.dart';
import '../widgets/connection/connection_status_bar.dart';
import '../widgets/connection/connect_button.dart';
import '../widgets/dashboard/jam_alert_banner.dart';
import '../widgets/dashboard/subghz_card.dart';
import '../widgets/dashboard/wifi_card.dart';
import '../widgets/charts/rssi_line_chart.dart';
import '../widgets/charts/chart_time_range_selector.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(latestScanProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Jam-mer Scanner',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        const ConnectionStatusBar(),
        Expanded(
          child: snapshot == null
              ? _buildEmptyState(ref)
              : _buildDashboard(snapshot),
        ),
      ],
    );
  }

  Widget _buildEmptyState(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bluetooth_searching, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          const Text(
            'Connect to Flipper Zero\nto see scan data',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 15),
          ),
          const SizedBox(height: 24),
          const ConnectButton(),
        ],
      ),
    );
  }

  Widget _buildDashboard(dynamic snapshot) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        JamAlertBanner(snapshot: snapshot),
        SubGhzCard(snapshot: snapshot),
        WifiCard(snapshot: snapshot),
        const ChartTimeRangeSelector(),
        const RssiLineChart(),
      ],
    );
  }
}
