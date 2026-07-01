import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../widgets/weather_icon.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(
        context,
        listen: false,
      ).loadWeather('Santiago');
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isWide = size.width > 600;
    final weatherProvider = context.watch<WeatherProvider>();

    Widget content;
    if (weatherProvider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (weatherProvider.errorMessage != null) {
      content = Center(child: Text('Error: ${weatherProvider.errorMessage}'));
    } else if (weatherProvider.weather == null) {
      content = const Center(child: Text('No hay datos disponibles'));
    } else {
      final weather = weatherProvider.weather!;
      final leftSection = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            weatherProvider.displayTemperature,
            style: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            weather.city,
            style: const TextStyle(fontSize: 24, color: Colors.black87),
          ),
          const SizedBox(height: 24),
          Text(
            'Humedad: ${weather.humidity}% | Viento: 12 km/h',
            style: const TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          Text(
            'BLE wearable',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            weatherProvider.bleStatus,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          if (weatherProvider.bleError != null)
            Text(
              weatherProvider.bleError!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton(
                onPressed: () async {
                  final provider = Provider.of<WeatherProvider>(
                    context,
                    listen: false,
                  );
                  final selectedCity = await Navigator.push<String?>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SearchScreen(),
                    ),
                  );
                  if (!mounted) return;
                  if (selectedCity != null) {
                    provider.loadWeather(selectedCity);
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text('Buscar Ciudades'),
                ),
              ),
              OutlinedButton(
                onPressed: weatherProvider.toggleTemperatureUnit,
                child: Text(
                  'Cambiar a ${weatherProvider.temperatureUnit == '°C' ? '°F' : '°C'}',
                ),
              ),
              OutlinedButton(
                onPressed: weatherProvider.isScanning
                    ? null
                    : () async {
                        await weatherProvider.scanBleDevices();
                      },
                child: Text(
                  weatherProvider.isScanning
                      ? 'Buscando...'
                      : 'Buscar dispositivos BLE',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (weatherProvider.isConnecting)
            const Center(child: CircularProgressIndicator()),
          if (weatherProvider.bleDevices.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dispositivos encontrados',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...weatherProvider.bleDevices.map(
                        (device) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(device.name),
                          subtitle: Text(device.deviceId),
                          trailing: const Icon(Icons.bluetooth),
                          onTap: weatherProvider.isConnecting
                              ? null
                              : () async {
                                  await weatherProvider.connectBleDevice(
                                    device.deviceId,
                                  );
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );

      final rightSection = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeatherIcon(condition: weather.condition, size: 140),
          const SizedBox(height: 16),
          Text(
            weather.condition[0].toUpperCase() + weather.condition.substring(1),
            style: const TextStyle(fontSize: 20, color: Colors.blue),
          ),
        ],
      );

      content = isWide
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: leftSection),
                const SizedBox(width: 32),
                rightSection,
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [leftSection, const SizedBox(height: 32), rightSection],
            );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Clima Actual'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: content),
      ),
    );
  }
}
