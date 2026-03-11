import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/scan_snapshot.dart';

class DataParser {
  static int _parseCount = 0;
  static int _errorCount = 0;

  /// Parse a JSON-line message from Flipper BLE serial into a ScanSnapshot.
  /// Returns null if the line can't be parsed.
  static ScanSnapshot? parse(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return null;

    _parseCount++;
    try {
      final json = jsonDecode(trimmed) as Map<String, dynamic>;
      final snapshot = ScanSnapshot.fromJson(json);
      if (_parseCount <= 5) {
        debugPrint('[Parser] Parsed snapshot #$_parseCount: tick=${snapshot.tick}, '
            '${snapshot.subGhzBands.length} bands, ${snapshot.wifiChannels.length} wifi');
      } else if (_parseCount % 50 == 0) {
        debugPrint('[Parser] Total parsed: $_parseCount (errors: $_errorCount)');
      }
      return snapshot;
    } catch (e) {
      _errorCount++;
      if (_errorCount <= 10) {
        debugPrint('[Parser] Error #$_errorCount parsing: "$trimmed"');
        debugPrint('[Parser] Exception: $e');
      }
      return null;
    }
  }

  /// Split a raw byte buffer into individual lines, returning
  /// complete lines and any remaining incomplete fragment.
  static ({List<String> lines, String remainder}) splitLines(
    String buffer,
    String remainder,
  ) {
    final combined = remainder + buffer;
    final parts = combined.split('\n');
    final completeLines = parts.sublist(0, parts.length - 1);
    return (lines: completeLines, remainder: parts.last);
  }
}
