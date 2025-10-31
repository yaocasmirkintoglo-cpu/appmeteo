import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const PrevisionInterface(title: 'Flutter Demo Home Page'),
    );
  }
}

class PrevisionInterface extends StatefulWidget {
  const PrevisionInterface({super.key, required this.title});
  final String title;

  @override
  State<PrevisionInterface> createState() => _PrevisionInterfaceState();
}

class _PrevisionInterfaceState extends State<PrevisionInterface> {
  bool isLoading = false;
  String? temperature;
  String? description;

  final TextEditingController _controllerVille = TextEditingController();
  Future<void> recupererDonnees(String city) async {
    final apikey = '50a43ffa976dba467e2a20c827b47f25';
    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apikey&units=metric&lang=fr';
    try {
      final response = await http.get(Uri.parse(url));
      Map<String, dynamic>? donneesMeteo;
      if (response.statusCode == 200) {
        donneesMeteo = json.decode(response.body);
        debugPrint('Données récupérées : $donneesMeteo');
        final temperature = donneesMeteo?['main']['temp'];
        final description = donneesMeteo?['weather'][0]['description'];
        debugPrint('Température : $temperature °C');
        debugPrint('Description : $description');
        setState(() {
          this.temperature = temperature.toString();
          this.description = description.toString();
        });
      } else {
        debugPrint('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Erreur lors de la requete : $e');
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Prévision météo',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image(image: AssetImage('assets/images/meteo.jpg')),
            SizedBox(height: 20),
            TextField(
              controller: _controllerVille,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Entrez le nom de la ville',
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  isLoading = true;
                  recupererDonnees(_controllerVille.text);
                });

                // Action à effectuer lors du clic sur le bouton
              },
              label: const Text('Obtenir la météo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                textStyle: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : temperature != null && description != null
                ? Column(
                    children: [
                      Text(
                        'Température: $temperature °C',
                        style: TextStyle(fontSize: 20),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Description: $description',
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  )
                : Container(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class Meteo {
  final String ville;
  final double temperature;
  final String description;

  Meteo({
    required this.ville,
    required this.temperature,
    required this.description,
  });

  factory Meteo.fromJson(Map<String, dynamic> json) {
    return Meteo(
      ville: json['name'],
      temperature: json['main']['temp'].toDouble(),
      description: json['weather'][0]['description'],
    );
  }
}
