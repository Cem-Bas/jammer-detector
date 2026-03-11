import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/ble_constants.dart';

enum BleConnectionState { disconnected, scanning, connecting, connected }

class BleService {
  final FlutterReactiveBle _ble = FlutterReactiveBle();

  StreamSubscription<DiscoveredDevice>? _scanSub;
  StreamSubscription<ConnectionStateUpdate>? _connectionSub;
  StreamSubscription<List<int>>? _notifySub;

  final _connectionStateController =
      StreamController<BleConnectionState>.broadcast();
  final _dataController = StreamController<String>.broadcast();
  final _devicesController =
      StreamController<List<DiscoveredDevice>>.broadcast();

  BleConnectionState _currentState = BleConnectionState.disconnected;

  Stream<BleConnectionState> get connectionState =>
      _connectionStateController.stream;

  Stream<String> get dataStream => _dataController.stream;
  Stream<List<DiscoveredDevice>> get discoveredDevices =>
      _devicesController.stream;

  BleConnectionState get currentState => _currentState;

  void _setState(BleConnectionState state) {
    _currentState = state;
    _connectionStateController.add(state);
  }

  String? _connectedDeviceId;
  final List<DiscoveredDevice> _devices = [];
  String _rxRemainder = '';
  int _connectRetries = 0;
  int _dataCount = 0;

  static const _settingsBox = 'ble_settings';
  static const _lastDeviceKey = 'last_device_id';

  /// Save last connected device for auto-reconnect
  Future<void> _saveLastDevice(String deviceId) async {
    final box = await Hive.openBox(_settingsBox);
    await box.put(_lastDeviceKey, deviceId);
    debugPrint('[BLE] Saved last device: $deviceId');
  }

  /// Get last connected device ID
  Future<String?> _getLastDevice() async {
    final box = await Hive.openBox(_settingsBox);
    return box.get(_lastDeviceKey) as String?;
  }

  /// Request BLE permissions (Android 12+ needs runtime grants)
  Future<bool> _requestPermissions() async {
    if (Platform.isAndroid) {
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
      ].request();

      return statuses.values.every(
        (s) => s.isGranted || s.isLimited,
      );
    }
    // iOS permissions are handled via Info.plist
    return true;
  }

  /// Auto-connect: try last known device first, then scan
  void autoConnect() async {
    final granted = await _requestPermissions();
    if (!granted) return;

    // Try direct reconnect to last known device
    final lastId = await _getLastDevice();
    if (lastId != null) {
      debugPrint('[BLE] Auto-connect: reconnecting to saved device $lastId');
      connect(lastId);
      return;
    }

    // No saved device — scan for any Flipper
    debugPrint('[BLE] Auto-connect: no saved device, scanning...');
    _setState(BleConnectionState.scanning);
    _scanSub?.cancel();
    final Set<String> seenIds = {};
    _scanSub = _ble.scanForDevices(
      withServices: [],
      scanMode: ScanMode.lowLatency,
    ).listen((device) {
      if (seenIds.add(device.id) && device.name.isNotEmpty) {
        debugPrint('[BLE] #${seenIds.length} "${device.name}" (${device.id}) rssi=${device.rssi}');
      }
    }, onError: (e) {
      debugPrint('[BLE] Scan error: $e');
      _setState(BleConnectionState.disconnected);
    });

    // Give up after timeout
    Future.delayed(const Duration(seconds: 30), () {
      if (_connectedDeviceId == null &&
          _currentState == BleConnectionState.scanning) {
        debugPrint('[BLE] Scan timeout, no device found');
        stopScan();
      }
    });
  }

  /// Start scanning for Flipper Zero devices
  void startScan() async {
    _devices.clear();
    _setState(BleConnectionState.scanning);

    final granted = await _requestPermissions();
    if (!granted) {
      debugPrint('[BLE] Permissions not granted');
      _setState(BleConnectionState.disconnected);
      return;
    }

    debugPrint('[BLE] Starting manual scan...');
    _scanSub?.cancel();
    _scanSub = _ble.scanForDevices(
      withServices: [],
      scanMode: ScanMode.lowLatency,
    ).listen(
      (device) {
        // Show devices with a name (filters out anonymous beacons)
        if (device.name.isNotEmpty) {
          final isNew = !_devices.any((d) => d.id == device.id);
          if (isNew) {
            debugPrint('[BLE] New device: "${device.name}" (${device.id})');
          }
          final idx = _devices.indexWhere((d) => d.id == device.id);
          if (idx >= 0) {
            _devices[idx] = device;
          } else {
            _devices.add(device);
          }
          _devicesController.add(List.unmodifiable(_devices));
        }
      },
      onError: (e) {
        debugPrint('[BLE] Scan error: $e');
        _setState(BleConnectionState.disconnected);
      },
    );

    // Auto-stop scan after timeout
    Future.delayed(const Duration(seconds: 30), () {
      if (_connectedDeviceId == null) {
        debugPrint('[BLE] Manual scan timeout');
        stopScan();
      }
    });
  }

  void stopScan() {
    _scanSub?.cancel();
    _scanSub = null;
    if (_connectedDeviceId == null) {
      _setState(BleConnectionState.disconnected);
    }
  }

  /// Connect to a specific Flipper device
  void connect(String deviceId) async {
    stopScan();
    _setState(BleConnectionState.connecting);
    _rxRemainder = '';
    _connectRetries = 0;
    _connectToDevice(deviceId);
  }

  void _connectToDevice(String deviceId) {
    debugPrint('[BLE] Connecting to $deviceId (attempt ${_connectRetries + 1})');
    _connectionSub?.cancel();
    _connectionSub = _ble
        .connectToDevice(
      id: deviceId,
      connectionTimeout: const Duration(seconds: 15),
    )
        .listen(
      (update) {
        debugPrint('[BLE] Connection state: ${update.connectionState}');
        switch (update.connectionState) {
          case DeviceConnectionState.connected:
            _connectedDeviceId = deviceId;
            _connectRetries = 0;
            _setState(BleConnectionState.connected);
            _saveLastDevice(deviceId);
            // Clear stale GATT cache (now that we're connected),
            // then re-discover services before subscribing
            _refreshAndSubscribe(deviceId);
            break;
          case DeviceConnectionState.disconnected:
            _connectedDeviceId = null;
            _notifySub?.cancel();
            // Retry on unexpected disconnect during connect
            if (_currentState == BleConnectionState.connecting ||
                _currentState == BleConnectionState.connected) {
              _retryConnect(deviceId);
            } else {
              _setState(BleConnectionState.disconnected);
            }
            break;
          default:
            break;
        }
      },
      onError: (e) {
        debugPrint('[BLE] Connection error: $e');
        _connectedDeviceId = null;
        _retryConnect(deviceId);
      },
    );
  }

  void _retryConnect(String deviceId) {
    _connectRetries++;
    if (_connectRetries <= BleConstants.maxReconnectAttempts) {
      debugPrint('[BLE] Retrying in ${BleConstants.reconnectDelay.inSeconds}s '
          '(attempt $_connectRetries/${BleConstants.maxReconnectAttempts})');
      _setState(BleConnectionState.connecting);
      Future.delayed(BleConstants.reconnectDelay, () {
        if (_currentState == BleConnectionState.connecting) {
          _connectToDevice(deviceId);
        }
      });
    } else {
      debugPrint('[BLE] Max retries reached, giving up');
      _setState(BleConnectionState.disconnected);
    }
  }

  Future<void> _refreshAndSubscribe(String deviceId) async {
    // Negotiate higher MTU so full JSON messages fit in fewer packets
    try {
      final mtu = await _ble.requestMtu(deviceId: deviceId, mtu: 512);
      debugPrint('[BLE] MTU negotiated: $mtu');
    } catch (e) {
      debugPrint('[BLE] MTU negotiation failed (non-fatal): $e');
    }

    await Future.delayed(const Duration(milliseconds: 500));
    if (_connectedDeviceId != deviceId) return;
    _subscribeToNotifications(deviceId, BleConstants.txCharUuid);
  }

  void _subscribeToNotifications(String deviceId, Uuid charUuid) {
    final characteristic = QualifiedCharacteristic(
      serviceId: BleConstants.serviceUuid,
      characteristicId: charUuid,
      deviceId: deviceId,
    );

    debugPrint('[BLE] Subscribing to notifications on $charUuid...');
    _dataCount = 0;
    _notifySub?.cancel();
    _notifySub = _ble.subscribeToCharacteristic(characteristic).listen(
      (data) {
        final chunk = utf8.decode(data, allowMalformed: true);
        _dataCount++;
        if (_dataCount <= 5) {
          debugPrint('[BLE] RX chunk #$_dataCount (${data.length} bytes): ${chunk.length > 120 ? '${chunk.substring(0, 120)}...' : chunk}');
        } else if (_dataCount % 50 == 0) {
          debugPrint('[BLE] RX total chunks: $_dataCount');
        }
        final result = _splitLines(chunk);
        for (final line in result.lines) {
          if (line.isNotEmpty) {
            if (_dataCount <= 5) {
              debugPrint('[BLE] Complete line: ${line.length > 120 ? '${line.substring(0, 120)}...' : line}');
            }
            _dataController.add(line);
          }
        }
        _rxRemainder = result.remainder;
      },
      onError: (e) {
        debugPrint('[BLE] Notification error: $e');
      },
      onDone: () {
        debugPrint('[BLE] Notification stream CLOSED');
      },
    );
    debugPrint('[BLE] Notification subscription active');
  }

  ({List<String> lines, String remainder}) _splitLines(String chunk) {
    final combined = _rxRemainder + chunk;
    final parts = combined.split('\n');
    return (
      lines: parts.sublist(0, parts.length - 1),
      remainder: parts.last,
    );
  }

  /// Send a command to the Flipper
  Future<void> sendCommand(String command) async {
    if (_connectedDeviceId == null) return;

    final characteristic = QualifiedCharacteristic(
      serviceId: BleConstants.serviceUuid,
      characteristicId: BleConstants.rxCharUuid,
      deviceId: _connectedDeviceId!,
    );

    final data = utf8.encode('$command\n');
    await _ble.writeCharacteristicWithResponse(characteristic, value: data);
  }

  void disconnect() {
    _notifySub?.cancel();
    _connectionSub?.cancel();
    _connectedDeviceId = null;
    _setState(BleConnectionState.disconnected);
  }

  void dispose() {
    _scanSub?.cancel();
    _notifySub?.cancel();
    _connectionSub?.cancel();
    _connectionStateController.close();
    _dataController.close();
    _devicesController.close();
  }
}
