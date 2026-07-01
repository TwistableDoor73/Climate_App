import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleDiscoveredDevice {
  final String deviceId;
  final String name;

  const BleDiscoveredDevice({required this.deviceId, required this.name});
}

class BleWeatherPayload {
  final int temperature;
  final String city;
  final String condition;
  final int humidity;

  const BleWeatherPayload({
    required this.temperature,
    required this.city,
    required this.condition,
    required this.humidity,
  });
}

class BleService {
  static const String targetCharacteristicUuid =
      '00002a6e-0000-1000-8000-00805f9b34fb';

  Future<List<BleDiscoveredDevice>> scanForDevices() async {
    await FlutterBluePlus.turnOn();
    await FlutterBluePlus.stopScan();

    final discovered = <String, BleDiscoveredDevice>{};

    final subscription = FlutterBluePlus.scanResults.listen((results) {
      for (final result in results) {
        final deviceId = result.device.remoteId.str;
        final name = result.device.platformName.isNotEmpty
            ? result.device.platformName
            : 'Dispositivo BLE';

        discovered.putIfAbsent(
          deviceId,
          () => BleDiscoveredDevice(deviceId: deviceId, name: name),
        );
      }
    });

    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      await Future.delayed(const Duration(seconds: 8));
    } finally {
      await FlutterBluePlus.stopScan();
      await subscription.cancel();
    }

    return discovered.values.toList();
  }

  Future<void> connect(String deviceId) async {
    final device = await _findDevice(deviceId);
    await device.connect(timeout: const Duration(seconds: 10));
    await device.discoverServices();
  }

  Future<BleWeatherPayload> readCharacteristic(String deviceId) async {
    final device = await _findDevice(deviceId);
    final services = await device.discoverServices();

    for (final service in services) {
      for (final characteristic in service.characteristics) {
        final uuid = characteristic.uuid.toString().toLowerCase();
        if (uuid == targetCharacteristicUuid.toLowerCase() ||
            uuid.endsWith('2a6e')) {
          final payload = await characteristic.read();
          return _validateAndParse(payload);
        }
      }
    }

    throw Exception('No se encontró una característica BLE compatible');
  }

  Future<void> disconnect(String deviceId) async {
    final device = await _findDevice(deviceId);
    await device.disconnect();
  }

  Future<BluetoothDevice> _findDevice(String deviceId) async {
    final connected = FlutterBluePlus.connectedDevices;
    for (final device in connected) {
      if (device.remoteId.str == deviceId) {
        return device;
      }
    }

    throw Exception('No se encontró el dispositivo BLE solicitado');
  }

  BleWeatherPayload _validateAndParse(List<int> payload) {
    if (payload.isEmpty) {
      throw Exception('La respuesta BLE está vacía');
    }

    final decoded = utf8.decode(payload, allowMalformed: true).trim();
    if (decoded.isEmpty) {
      throw Exception('La respuesta BLE no contiene datos válidos');
    }

    final parts = decoded.split('|');
    if (parts.length >= 4) {
      final temperature = int.tryParse(parts[0]);
      final city = parts[1].trim();
      final humidity = int.tryParse(parts[2]);
      final condition = parts[3].trim().toLowerCase();

      if (temperature == null || !temperature.between(-60, 60)) {
        throw Exception('Temperatura inválida recibida por BLE');
      }
      if (city.isEmpty || city.length > 50) {
        throw Exception('Nombre de ciudad inválido recibido por BLE');
      }
      if (humidity == null || humidity < 0 || humidity > 100) {
        throw Exception('Humedad inválida recibida por BLE');
      }
      if (!['sunny', 'cloudy', 'rainy', 'snowy'].contains(condition)) {
        throw Exception('Condición inválida recibida por BLE');
      }

      return BleWeatherPayload(
        temperature: temperature,
        city: city,
        condition: condition,
        humidity: humidity,
      );
    }

    throw Exception('Formato BLE no soportado');
  }
}

extension IntRange on int {
  bool between(int min, int max) {
    return this >= min && this <= max;
  }
}
