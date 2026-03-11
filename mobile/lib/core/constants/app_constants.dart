import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // RSSI display range
  static const double rssiFloor = -95.0;
  static const double rssiCeil = -20.0;

  // Default thresholds
  static const double defaultSubGhzThreshold = -45.0;
  static const double defaultWifiThreshold = -40.0;
  static const double thresholdMin = -85.0;
  static const double thresholdMax = -10.0;
  static const double thresholdStep = 5.0;

  // Chart settings
  static const int chartMaxDataPoints = 300; // 5 min at 1/sec
  static const Duration chartUpdateInterval = Duration(seconds: 1);

  // Time range options for chart (seconds)
  static const List<int> chartTimeRanges = [30, 60, 300];
  static const List<String> chartTimeRangeLabels = ['30s', '1m', '5m'];

  // History
  static const int maxEventLogEntries = 1000;
}

class SignalColors {
  SignalColors._();

  static const Color excellent = Color(0xFF4CAF50);
  static const Color good = Color(0xFF8BC34A);
  static const Color fair = Color(0xFFFFEB3B);
  static const Color poor = Color(0xFFFF9800);
  static const Color terrible = Color(0xFFF44336);
  static const Color jammed = Color(0xFFFF1744);

  static Color forRssi(double rssi) {
    if (rssi > -30) return excellent;
    if (rssi > -50) return good;
    if (rssi > -60) return fair;
    if (rssi > -70) return poor;
    return terrible;
  }
}
