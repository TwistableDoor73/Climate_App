import 'package:flutter/material.dart';

class WeatherIcon extends StatelessWidget {
  final String condition;
  final double size;

  const WeatherIcon({Key? key, this.condition = 'cloudy', this.size = 80})
    : super(key: key);

  IconData get iconData {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return Icons.wb_sunny;
      case 'rainy':
        return Icons.beach_access;
      case 'cloudy':
        return Icons.cloud;
      default:
        return Icons.wb_cloudy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Icon(iconData, size: size, color: Colors.blue);
  }
}
