import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/ble_service.dart';
import '../utils/weather_utils.dart';

class WeatherProvider extends ChangeNotifier {
  final BleService _bleService = BleService();

  Weather? _weather;
  bool _isLoading = false;
  String? _errorMessage;
  int _tempUnit = 0; // 0 = Celsius, 1 = Fahrenheit
  List<BleDiscoveredDevice> _bleDevices = [];
  bool _isScanning = false;
  bool _isConnecting = false;
  bool _isBleConnected = false;
  String _bleStatus = 'Sin conexión BLE';
  String? _bleError;

  Weather? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get temperatureUnit => _tempUnit == 0 ? '°C' : '°F';
  List<BleDiscoveredDevice> get bleDevices => _bleDevices;
  bool get isScanning => _isScanning;
  bool get isConnecting => _isConnecting;
  bool get isBleConnected => _isBleConnected;
  String get bleStatus => _bleStatus;
  String? get bleError => _bleError;

  String get displayTemperature {
    if (_weather == null) {
      return '--';
    }

    if (_tempUnit == 0) {
      return '${_weather!.temperature}°C';
    }

    final fahrenheit = WeatherUtils.celsiusToFahrenheit(_weather!.temperature);
    return '${fahrenheit.toStringAsFixed(1)}°F';
  }

  Future<void> loadWeather(String city) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      _weather = Weather(
        city: city,
        temperature: 24,
        condition: 'cloudy',
        humidity: 65,
      );
    } catch (e) {
      _errorMessage = 'Error loading weather: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> scanBleDevices() async {
    _isScanning = true;
    _bleError = null;
    _bleStatus = 'Buscando dispositivos BLE...';
    notifyListeners();

    try {
      final devices = await _bleService.scanForDevices();
      _bleDevices = devices;
      _bleStatus = devices.isEmpty
          ? 'No se encontraron dispositivos BLE'
          : 'Dispositivos encontrados';
    } catch (e) {
      _bleStatus = 'Sin conexión BLE';
      _bleError = 'Error al escanear: $e';
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> connectBleDevice(String deviceId) async {
    _isConnecting = true;
    _bleError = null;
    _bleStatus = 'Conectando...';
    notifyListeners();

    try {
      await _bleService.connect(deviceId);
      final payload = await _bleService.readCharacteristic(deviceId);

      _weather = Weather(
        city: payload.city,
        temperature: payload.temperature,
        condition: payload.condition,
        humidity: payload.humidity,
      );
      _isBleConnected = true;
      _bleStatus = 'Conectado BLE';
    } catch (e) {
      _isBleConnected = false;
      _bleStatus = 'Sin conexión BLE';
      _bleError = 'Error BLE: $e';
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnectBleDevice() async {
    try {
      await _bleService.disconnect(_bleDevices.first.deviceId);
    } catch (_) {}

    _isBleConnected = false;
    _bleStatus = 'Sin conexión BLE';
    notifyListeners();
  }

  void toggleTemperatureUnit() {
    _tempUnit = _tempUnit == 0 ? 1 : 0;
    notifyListeners();
  }

  void updateTemperature(int newTemp) {
    if (_weather != null && WeatherUtils.isValidTemperature(newTemp)) {
      _weather = Weather(
        city: _weather!.city,
        temperature: newTemp,
        condition: _weather!.condition,
        humidity: _weather!.humidity,
      );
      notifyListeners();
    }
  }
}
