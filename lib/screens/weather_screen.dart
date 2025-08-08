import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _controller = TextEditingController();
  String city = 'Beirut';
  Map<String, dynamic>? weatherData;
  bool isLoading = false;

  final String apiKey = '9083bce7f2754514c12141e6a3b87391'; // 🧠 Replace with your real API key

  @override
  void initState() {
    super.initState();
    final box = Hive.box('settings');
    city = box.get('lastCity', defaultValue: 'Beirut');
    _controller.text = city;
    fetchWeather(city);
  }

  Future<void> fetchWeather(String cityName) async {
    setState(() => isLoading = true);
    try {
      final url =
          'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          weatherData = jsonDecode(response.body);
          city = cityName;
        });
        Hive.box('settings').put('lastCity', cityName);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('City not found')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather App')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Search city',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    fetchWeather(_controller.text.trim());
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (isLoading)
              const CircularProgressIndicator()
            else if (weatherData != null)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${weatherData!['name']}',
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${weatherData!['main']['temp']} °C',
                      style: const TextStyle(fontSize: 26),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${weatherData!['weather'][0]['description']}',
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 10),
                    Image.network(
                      'http://openweathermap.org/img/wn/${weatherData!['weather'][0]['icon']}@2x.png',
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
