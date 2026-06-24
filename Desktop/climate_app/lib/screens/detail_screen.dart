import 'package:flutter/material.dart';
import '../widgets/temperature_card.dart';
import '../widgets/weather_icon.dart';

class DetailScreen extends StatelessWidget {
  final String city;

  const DetailScreen({Key? key, required this.city}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width > 600;

    final forecast = [
      {'day': 'Lun', 'temp': '24°C', 'icon': 'sunny'},
      {'day': 'Mar', 'temp': '26°C', 'icon': 'sunny'},
      {'day': 'Mié', 'temp': '20°C', 'icon': 'cloudy'},
      {'day': 'Jue', 'temp': '25°C', 'icon': 'cloudy'},
      {'day': 'Vie', 'temp': '28°C', 'icon': 'sunny'},
    ];

    final forecastCards = forecast
        .map(
          (item) => TemperatureCard(
            day: item['day']!,
            temperature: item['temp']!,
            iconName: item['icon']!,
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('$city - 5 Días'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Column(
                children: const [
                  WeatherIcon(condition: 'sunny', size: 120),
                  SizedBox(height: 16),
                  Text(
                    'Pronóstico semanal',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: forecastCards
                          .map((card) => Expanded(child: card))
                          .toList(),
                    )
                  : ListView.separated(
                      itemCount: forecastCards.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) => forecastCards[index],
                    ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Volver'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
