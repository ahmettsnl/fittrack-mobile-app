import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static const String url = 'https://exercisedb.p.rapidapi.com/exercises';

  static Map<String, String> get headers => {
    'X-RapidAPI-Key': dotenv.env['RAPID_API_KEY'] ?? '',
    'X-RapidAPI-Host': 'exercisedb.p.rapidapi.com',
  };

  static Future<List<dynamic>> fetchExercises() async {
    final response = await http.get(Uri.parse(url), headers: headers);

    print("STATUS: ${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Status code: ${response.statusCode}');
    }
  }
}

class SpoonacularNutritionService {
  static String get apiKey => dotenv.env['SPOONACULAR_API_KEY'] ?? '';

  static Future<Map<String, double>> getNutrition(String food) async {
    final url = Uri.parse(
      "https://api.spoonacular.com/recipes/guessNutrition?title=$food&apiKey=$apiKey",
    );

    final response = await http.get(url);

    print("SPOON STATUS: ${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {
        "calories": double.tryParse(data["calories"]["value"].toString()) ?? 0,
        "protein": double.tryParse(data["protein"]["value"].toString()) ?? 0,
        "fat": double.tryParse(data["fat"]["value"].toString()) ?? 0,
        "carbs": double.tryParse(data["carbs"]["value"].toString()) ?? 0,
      };
    }

    return {
      "calories": 0,
      "protein": 0,
      "fat": 0,
      "carbs": 0,
    };
  }
}

class SpoonacularMealPlanService {
  static String get apiKey => dotenv.env['SPOONACULAR_API_KEY'] ?? '';

  static Future<List<String>> generateMealPlan({
    required bool weekly,
    required int targetCalories,
    required String allergies,
  }) async {
    final timeFrame = weekly ? "week" : "day";

    final url = Uri.parse(
      "https://api.spoonacular.com/mealplanner/generate"
          "?timeFrame=$timeFrame"
          "&targetCalories=$targetCalories"
          "&exclude=$allergies"
          "&apiKey=$apiKey",
    );

    final response = await http.get(url);

    print("MEAL STATUS: ${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List<String> meals = [];

      if (weekly) {
        final week = data["week"];

        if (week != null) {
          week.forEach((dayName, dayData) {
            final dayMeals = dayData["meals"] ?? [];

            for (var meal in dayMeals) {
              meals.add(
                "${dayName.toString().toUpperCase()}|${meal["title"]}",
              );
            }
          });
        }
      } else {
        final dayMeals = data["meals"] ?? [];

        for (var meal in dayMeals) {
          meals.add(meal["title"]);
        }
      }

      return meals;
    }

    return [];
  }
}