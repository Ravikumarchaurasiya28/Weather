import 'package:flutter/material.dart';

class AdditionalForecast extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const AdditionalForecast({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 50),
        SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 18)),
        SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 18)),
      ],
    );
  }
}
