import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exercise.dart';

class ExerciseApi {
  static const String _baseUrl = "https://exercisedb.p.rapidapi.com/exercises";
  static const Map<String, String> _headers = {
    "X-RapidAPI-Key": "f9aecfc407mshecb2c502a241679p1ed229jsn750ec9f5556d", //api key
    "X-RapidAPI-Host": "exercisedb.p.rapidapi.com"
  };

  static Future<List<Exercise>> searchExercises(String query) async {
    final response = await http.get(
      Uri.parse("$_baseUrl/name/$query"),
      headers: _headers,
    );
    print(response.body); // <-- add this


    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => Exercise.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load exercises");
    }
  }
}
