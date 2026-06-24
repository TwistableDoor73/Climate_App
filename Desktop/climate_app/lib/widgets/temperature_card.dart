import 'package:flutter/material.dart';

class TemperatureCard extends StatelessWidget {
  final String day;
  final String temperature;
  final String iconName;

  const TemperatureCard({
    Key? key,
    required this.day,
    required this.temperature,
    required this.iconName,
  }) : super(key: key);

  IconData get iconData {
    switch (iconName.toLowerCase()) {
      case 'sunny':
        return Icons.wb_sunny;
      case 'cloudy':
        return Icons.cloud;
      default:
        return Icons.wb_cloudy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              day,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Icon(iconData, size: 36, color: Colors.blue),
            const SizedBox(height: 10),
            Text(temperature, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
