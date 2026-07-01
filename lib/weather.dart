import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class Weather extends StatefulWidget {
  final String city;
  const Weather(this.city, {super.key});

  @override
  State<Weather> createState() => _WeatherState();
}

const String _openWeatherApiKey = '5a8c9275bf4b22b3d8112e86b1d7e143';

class _WeatherState extends State<Weather> {
  List<dynamic>? weatherData;
  String? errorMessage;

  Future<void> getData(String url) async {
    try {
      final resp = await http.get(
        Uri.parse(url),
        headers: {'accept': 'application/json'},
      );
      if (!mounted) return;
      final decoded = json.decode(resp.body) as Map<String, dynamic>;
      if (resp.statusCode != 200) {
        setState(() {
          errorMessage =
              'API error ${resp.statusCode}: ${decoded['message'] ?? resp.body}';
        });
        return;
      }
      setState(() {
        weatherData = decoded['list'] as List<dynamic>;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Network error: $err';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final url =
        'https://api.openweathermap.org/data/2.5/forecast?q=${widget.city}&appid=$_openWeatherApiKey&units=metric';
    // ignore: avoid_print
    print(url);
    getData(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('City:${widget.city}'),
        backgroundColor: Colors.orange,
      ),
      body: (errorMessage != null)
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            )
          : (weatherData == null)
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
              itemCount: weatherData!.length,
              itemBuilder: (context, index) {
                final item = weatherData![index] as Map<String, dynamic>;
                final weather = (item['weather'] as List).first
                    as Map<String, dynamic>;
                final main = item['main'] as Map<String, dynamic>;
                final iconCode = weather['icon'] as String;
                final iconUrl =
                    'https://openweathermap.org/img/wn/$iconCode@2x.png';
                final dt = DateTime.fromMillisecondsSinceEpoch(
                  (item['dt'] as int) * 1000,
                );
                return Card(
                  color: Colors.deepOrangeAccent,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            CircleAvatar(
                              backgroundImage: NetworkImage(iconUrl),
                              backgroundColor: Colors.white,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    DateFormat('E dd/MM/yyyy').format(dt),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${DateFormat('HH:mm').format(dt)} | ${weather['main']}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${(main['temp'] as num).round()} °C',
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
