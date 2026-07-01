import 'package:flutter/material.dart';
import './weather.dart';

class WeatherForm extends StatefulWidget {
  const WeatherForm({super.key});

  @override
  State<WeatherForm> createState() => _WeatherFormState();
}

class _WeatherFormState extends State<WeatherForm> {
  String city = '';
  final TextEditingController cityEditingController = TextEditingController();

  @override
  void dispose() {
    cityEditingController.dispose();
    super.dispose();
  }

  void _submit() {
    if (city.trim().isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => Weather(city)),
    );
    cityEditingController.text = '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(city),
        backgroundColor: Colors.deepOrangeAccent,
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Tape a City..'),
              controller: cityEditingController,
              onChanged: (String str) {
                setState(() {
                  city = str;
                });
              },
              onSubmitted: (String str) => _submit(),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: _submit,
              child: const Text('Get Weather'),
            ),
          ),
        ],
      ),
    );
  }
}
