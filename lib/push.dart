import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PushPage extends StatefulWidget {
  const PushPage({super.key});

  @override
  State<PushPage> createState() => _PushPageState();
}

class _PushPageState extends State<PushPage> {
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
          'Push Exercises',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Triceps
              Column(
                children: [
                  Image.asset(
                    'assets/triceps.png',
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
                        fetchExercises('triceps');
                      },
                      child: const Text('Triceps'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Chest
              Column(
                children: [
                  Image.asset(
                    'assets/chest.png',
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
                        fetchExercises('pectorals');
                      },
                      child: const Text('Chest'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Shoulders
              Column(
                children: [
                  Image.asset(
                    'assets/shoulders.png',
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
                        fetchExercises('delts');
                      },
                      child: const Text('Shoulders'),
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