import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_summary.dart';

class FavoritesService {
  static final FavoritesService instance = FavoritesService._internal();
  FavoritesService._internal();

  static const String _storageKey = 'favorite_meals';

  final ValueNotifier<List<MealSummary>> favoritesNotifier =
  ValueNotifier<List<MealSummary>>([]);

  List<MealSummary> get favorites => favoritesNotifier.value;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? [];
    favoritesNotifier.value = rawList
        .map((item) => MealSummary.fromJson(jsonDecode(item)))
        .toList();
  }

  bool isFavorite(String mealId) {
    return favoritesNotifier.value.any((m) => m.id == mealId);
  }

  Future<void> toggleFavorite(MealSummary meal) async {
    final current = List<MealSummary>.from(favoritesNotifier.value);
    final index = current.indexWhere((m) => m.id == meal.id);

    if (index >= 0) {
      current.removeAt(index);
    } else {
      current.add(meal);
    }

    favoritesNotifier.value = current;
    final prefs = await SharedPreferences.getInstance();
    final encoded = current
        .map((m) => jsonEncode({
      'idMeal': m.id,
      'strMeal': m.name,
      'strMealThumb': m.thumbnail,
    }))
        .toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}
