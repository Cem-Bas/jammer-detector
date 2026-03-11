import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class BleConstants {
  BleConstants._();

  /// Flipper Zero BLE serial service UUID
  static final serviceUuid =
      Uuid.parse('8fe5b3d5-2e7f-4a98-2a48-7acc60fe0000');

  /// Flipper Zero BLE serial TX characteristic (Flipper → Phone, NOTIFY)
  static final txCharUuid =
      Uuid.parse('19ed82ae-ed21-4c9d-4145-228e61fe0000');

  /// Flipper Zero BLE serial RX characteristic (Phone → Flipper, WRITE)
  static final rxCharUuid =
      Uuid.parse('19ed82ae-ed21-4c9d-4145-228e62fe0000');

  /// Device name prefix to filter during scanning
  static const deviceNamePrefix = 'Flipper';

  /// BLE scan timeout
  static const scanTimeout = Duration(seconds: 15);

  /// Reconnect delay after disconnect
  static const reconnectDelay = Duration(seconds: 3);

  /// Max reconnect attempts
  static const maxReconnectAttempts = 5;
}
