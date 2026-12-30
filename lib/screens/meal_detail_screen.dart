import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_detail.dart';
import '../services/meal_api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealDetail? preloadedMeal;

  const MealDetailScreen({
    super.key,
    required this.mealId,
    this.preloadedMeal,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _apiService = MealApiService();
  MealDetail? _meal;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.preloadedMeal != null) {
      _meal = widget.preloadedMeal;
      _isLoading = false;
    } else {
      _loadMeal();
    }
  }

  Future<void> _loadMeal() async {
    try {
      final meal = await _apiService.fetchMealDetail(widget.mealId);
      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_meal?.name ?? 'Детали за рецепт')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              _meal!.thumbnail,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _meal!.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Состојки',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._meal!.ingredients.map(
                        (ing) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('• ${ing.name} — ${ing.measure}'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Инструкции',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _meal!.instructions,
                    style: const TextStyle(height: 1.4),
                  ),
                  if (_meal!.youtubeUrl != null) ...[
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () =>
                          _openYoutube(_meal!.youtubeUrl!),
                      icon: const Icon(Icons.play_circle_fill),
                      label: const Text('Гледај на YouTube'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

