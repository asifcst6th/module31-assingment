class Recipe {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  final String summary;
  final List<dynamic> extendedIngredients;
  final String instructions;

  Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
    required this.summary,
    required this.extendedIngredients,
    required this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      image: json['image'] ?? '',
      // Spoonacular API তে readyInMinutes নাও থাকতে পারে
      readyInMinutes: json['readyInMinutes'] ?? json['readyInMinutes'] ?? 30,
      servings: json['servings'] ?? 4,
      // summary এ HTML ট্যাগ থাকতে পারে
      summary: json['summary'] != null
          ? _parseHtmlString(json['summary'])
          : '',
      extendedIngredients: json['extendedIngredients'] ?? [],
      instructions: json['instructions'] != null
          ? _parseHtmlString(json['instructions'])
          : '',
    );
  }

  // HTML ট্যাগ রিমুভ করার জন্য
  static String _parseHtmlString(String htmlString) {
    final regex = RegExp(r'<[^>]*>');
    return htmlString.replaceAll(regex, '').trim();
  }
}