import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LegsPage extends StatefulWidget {
  const LegsPage({super.key});

  @override
  State<LegsPage> createState() => _LegsPageState();
}

class _LegsPageState extends State<LegsPage> {
  List<Map<String, dynamic>> exercises = [];

  Future<void> fetchExercises(String muscle) async {
    const String apiUrl = 'https://exercisedb.p.rapidapi.com/exercises/target/';
    const String apiKey = 'ac5e4916dfmsh17d6affc4f26de8p14f7a6jsn38fc61087fe4';
    const String apiHost = 'exercisedb.p.rapidapi.com';

    try {
      final response = await http.get(
        Uri.parse('$apiUrl$muscle'),
        headers: {
          'X-RapidAPI-Key': apiKey,
          'X-RapidAPI-Host': apiHost,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          exercises = data.map((e) {
            return {
              'name': e['name'],
              'gifUrl': e['gifUrl'],
            };
          }).toList();
        });
      } else {
        setState(() {
          exercises = [
            {'name': 'Failed to fetch exercises: ${response.statusCode}', 'gifUrl': ''}
          ];
        });
      }
    } catch (e) {
      setState(() {
        exercises = [
          {'name': 'Error: $e', 'gifUrl': ''}
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Legs Exercises',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Quads
              Column(
                children: [
                  Image.asset(
                    'assets/quads.png',
                    height: 80,
                    width: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 220,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(220, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        fetchExercises('quads');
                      },
                      child: const Text('Quads'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Hamstrings
              Column(
                children: [
                  Image.asset(
                    'assets/hamstrings.png',
                    height: 80,
                    width: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 220,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(220, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        fetchExercises('hamstrings');
                      },
                      child: const Text('Hamstrings'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Calves
              Column(
                children: [
                  Image.asset(
                    'assets/calves.png',
                    height: 80,
                    width: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 220,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(220, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        fetchExercises('calves');
                      },
                      child: const Text('Calves'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              ...exercises.map((exercise) {
                return Column(
                  children: [
                    Text(
                      exercise['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (exercise['gifUrl'] != null && exercise['gifUrl']!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Image.network(
                          exercise['gifUrl']!,
                          height: 200,
                          width: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}