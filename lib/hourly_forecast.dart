import 'package:flutter/material.dart';

class HourlyForecast extends StatelessWidget {
  final String time, temp;
  final IconData icon;
  const HourlyForecast({
    super.key,
    required this.time,
    required this.icon,
    required this.temp,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        elevation: 6,
        child: Column(
          children: [
            SizedBox(height: 8),
            Text(time, style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Icon(icon, size: 32),
            SizedBox(height: 8),
            Text(temp),
          ],
        ),
      ),
    );
  }
}
