import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: WeatherApp(toggleTheme: () {
        setState(() {
          isDark = !isDark;
        });
      }),
    );
  }
}

class WeatherApp extends StatefulWidget {
  final VoidCallback toggleTheme;
  const WeatherApp({super.key, required this.toggleTheme});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  int selectedIndex = 0;

  String city = "";
  String temp = "--";
  String desc = "";
  String icon = "";

  double? lat;
  double? lon;

  final String apiKey = "fb9268ce925572daa76d76c143e459cc";

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) return;

    Position pos = await Geolocator.getCurrentPosition();
    lat = pos.latitude;
    lon = pos.longitude;

    final url =
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric";

    final res = await http.get(Uri.parse(url));
    final data = json.decode(res.body);

    setState(() {
      city = data['name'];
      temp = data['main']['temp'].toString();
      desc = data['weather'][0]['description'];
      icon = data['weather'][0]['icon'];
    });
  }

  // 🏠 HOME UI
  Widget homePage() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.blue, Colors.purple],
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(city,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            if (icon.isNotEmpty)
              Image.network(
                "https://openweathermap.org/img/wn/$icon@2x.png",
              ),
            Text("$temp °C",
                style: const TextStyle(fontSize: 60, color: Colors.white)),
            Text(desc,
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  // 📍 LOCATION UI
  Widget locationPage() {
    return Center(
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, size: 50, color: Colors.red),
              Text(city, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 10),
              Text("Latitude: $lat"),
              Text("Longitude: $lon"),
            ],
          ),
        ),
      ),
    );
  }

  // 🗺 MAP UI (OpenStreetMap)
  Widget mapPage() {
    if (lat == null || lon == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(lat!, lon!),
        initialZoom: 14,
      ),
      children: [
        TileLayer(
          urlTemplate:
          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: 'com.example.my_first_flutter_app',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(lat!, lon!),
              width: 40,
              height: 40,
              child: const Icon(Icons.location_pin,
                  color: Colors.red, size: 40),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [homePage(), locationPage(), mapPage()];

    return Scaffold(
      appBar: AppBar(title: const Text("Weather App")),
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (i) => setState(() => selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.location_on), label: "Location"),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Map"),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.toggleTheme,
        child: const Icon(Icons.dark_mode),
      ),
    );
  }
}
