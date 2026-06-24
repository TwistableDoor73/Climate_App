import 'package:flutter/material.dart';
import '../widgets/weather_icon.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isWide = size.width > 600;

    final Widget leftSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '24°C',
          style: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Santiago de Querétaro',
          style: TextStyle(fontSize: 24, color: Colors.black87),
        ),
        const SizedBox(height: 24),
        const Text(
          'Humedad: 65% | Viento: 12 km/h',
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchScreen()),
            );
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text('Buscar Ciudades'),
          ),
        ),
      ],
    );

    final Widget rightSection = Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        WeatherIcon(condition: 'cloudy', size: 140),
        SizedBox(height: 16),
        Text('Nublado', style: TextStyle(fontSize: 20, color: Colors.blue)),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Clima Actual'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: isWide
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
                  children: [
                    leftSection,
                    const SizedBox(height: 32),
                    rightSection,
                  ],
                ),
        ),
      ),
    );
  }
}
