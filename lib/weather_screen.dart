import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:weather/additional_forecast.dart';
import 'package:weather/api_key.dart';
import 'package:weather/hourly_forecast.dart';
import 'package:intl/intl.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> weather;
  TextEditingController controller = TextEditingController();
  String cityName = 'Delhi';
  Future<Map<String, dynamic>> getCurrenWeather() async {
    try {
      final result = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$cityName,in&APPID=$apiKey',
        ),
      );
      final data = jsonDecode(result.body);

      if (data['cod'] != '200') throw 'An error occurred';

      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    weather = getCurrenWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Weather App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                weather = getCurrenWeather();
              });
            },
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: FutureBuilder(
          future: weather,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator.adaptive());
            }
        
            if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString()));
            }
        
            final data = snapshot.data!;
            final currentWeather = data['list'][0];
        
            final currTemp = currentWeather['main']['temp'] - 273.15;
            final currSky = currentWeather['weather'][0]['main'];
            final currHumidity = currentWeather['main']['humidity'];
            final currWindSpeed = currentWeather['wind']['speed'];
            final currPressure = currentWeather['main']['pressure'];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      filled: true,
                      hintText: 'Search City',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                    controller: controller,
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        setState(() {
                          cityName = value;
                          weather = getCurrenWeather();
                        });
                      }
                    },
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 10,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  '${currTemp.toStringAsFixed(1)} °C',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 16),
                                Icon(
                                  currSky == 'Clouds' || currSky == 'Rain'
                                      ? Icons.cloud
                                      : Icons.sunny,
                                  size: 64,
                                ),
                                SizedBox(height: 16),
                                Text(currSky, style: TextStyle(fontSize: 20)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Hourly Forecast',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      itemCount: 5,
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final hourlyForecast = data['list'][index + 1];
                        final hourlySky =
                            data['list'][index + 1]['weather'][0]['main'];
                        final hourlyTemp =
                            '${(hourlyForecast['main']['temp'] - 273.15).toStringAsFixed(1)} °C';
                        final time = DateTime.parse(hourlyForecast['dt_txt']);
                        return HourlyForecast(
                          time: DateFormat.jm().format(time),
                          icon: hourlySky == 'Clouds' || hourlySky == 'Rain'
                              ? Icons.cloud
                              : Icons.sunny,
                          temp: hourlyTemp,
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Additional Forecast',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      AdditionalForecast(
                        label: 'Humidity',
                        icon: Icons.water_drop,
                        value: currHumidity.toString(),
                      ),
                      AdditionalForecast(
                        label: 'Wind Speed',
                        icon: Icons.air,
                        value: currWindSpeed.toString(),
                      ),
                      AdditionalForecast(
                        label: 'Pressure',
                        icon: Icons.beach_access,
                        value: currPressure.toString(),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
