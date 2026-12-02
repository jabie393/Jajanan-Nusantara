/// Represents a single preparation step in a traditional snack recipe.
class CookingStep {
  const CookingStep({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  factory CookingStep.fromJson(Map<String, dynamic> json) {
    return CookingStep(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
    };
  }
}

/// Immutable data model representing an Indonesian traditional snack entry.
class SnackItem {
  const SnackItem({
    required this.id,
    required this.name,
    required this.origin,
    required this.category,
    required this.taste,
    required this.shortHistory,
    required this.fullHistory,
    required this.ingredients,
    required this.cookingTime,
    required this.cookingMethod,
    required this.difficulty,
    required this.steps,
    required this.tips,
    required this.imageAsset,
    required this.youtubeVideoId,
  });

  final String id;
  final String name;
  final String origin;
  final String category;
  final String taste;
  final String shortHistory;
  final String fullHistory;
  final List<String> ingredients;
  final String cookingTime;
  final String cookingMethod;
  final String difficulty;
  final List<CookingStep> steps;
  final String tips;
  final String imageAsset;
  final String youtubeVideoId;

  factory SnackItem.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawIngredients =
        json['ingredients'] as List<dynamic>? ?? const [];
    final List<dynamic> rawSteps = json['steps'] as List<dynamic>? ?? const [];

    return SnackItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      origin: json['origin'] as String? ?? '',
      category: json['category'] as String? ?? '',
      taste: json['taste'] as String? ?? '',
      shortHistory: json['short_history'] as String? ?? '',
      fullHistory: json['full_history'] as String? ?? '',
      ingredients: rawIngredients.map((item) => item.toString()).toList(),
      cookingTime: json['cooking_time'] as String? ?? '',
      cookingMethod: json['cooking_method'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(CookingStep.fromJson)
          .toList(),
      tips: json['tips'] as String? ?? '',
      imageAsset: json['image_asset'] as String? ?? '',
      youtubeVideoId: json['youtube_video_id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'origin': origin,
      'category': category,
      'taste': taste,
      'short_history': shortHistory,
      'full_history': fullHistory,
      'ingredients': ingredients,
      'cooking_time': cookingTime,
      'cooking_method': cookingMethod,
      'difficulty': difficulty,
      'steps': steps.map((step) => step.toJson()).toList(),
      'tips': tips,
      'image_asset': imageAsset,
      'youtube_video_id': youtubeVideoId,
    };
  }
}
