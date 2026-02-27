import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clima App',
      theme: ThemeData.dark(),
      home: const WeatherSearchScreen(),
    );
  }
}

class WeatherSearchScreen extends StatefulWidget {
  const WeatherSearchScreen({super.key});

  @override
  State<WeatherSearchScreen> createState() => _WeatherSearchScreenState();
}

class _WeatherSearchScreenState extends State<WeatherSearchScreen> {
  final String apiKey = "0de130d37d66e69e727b1564e3b9c061";
  final TextEditingController cityController = TextEditingController();

  Map<String, dynamic>? weatherData;
  String errorMessage = "";

  Future<void> fetchWeather(String city) async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=es",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        weatherData = json.decode(response.body);
        errorMessage = "";
      });
    } else {
      setState(() {
        weatherData = null;
        errorMessage = "Ciudad no encontrada";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("SkyWatch", style: TextStyle(color: Colors.white70, fontSize: 50), ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Fondo
          SizedBox.expand(
            child: Image.asset(
              "assets/imagenes/ajolotito.jpg",
              fit: BoxFit.cover,
            ),
          ),

          // Capa oscura
          Container(
            color: Colors.black.withOpacity(0.55),
          ),

          // Contenido
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 25),
                child: Column(
                  children: [
                    const SizedBox(height: 0),

                    // Buscador
                    TextField(
                      controller: cityController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Ingrese una ciudad",
                        hintStyle:
                        const TextStyle(color: Colors.white70),
                        prefixIcon: const Icon(Icons.search,
                            color: Colors.white),
                        filled: true,
                        fillColor: Colors.black38,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton.icon(
                      onPressed: () {
                        if (cityController.text.trim().isNotEmpty) {
                          fetchWeather(
                              cityController.text.trim());
                        }
                      },
                      icon: const Icon(Icons.cloud),
                      label: const Text("Consultar clima"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    if (errorMessage.isNotEmpty)
                      Text(
                        errorMessage,
                        style: const TextStyle(
                            color: Colors.red, fontSize: 18),
                      ),

                    if (weatherData != null) ...[
                      Text(
                        weatherData!["name"],
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Image.network(
                        "https://openweathermap.org/img/wn/${weatherData!["weather"][0]["icon"]}@2x.png",
                      ),

                      Text(
                        "${weatherData!["main"]["temp"].toStringAsFixed(1)} °C",
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        weatherData!["weather"][0]["description"]
                            .toString()
                            .toUpperCase(),
                        style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white70),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}