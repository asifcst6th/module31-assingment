import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

class ApiService {
  static const String apiKey = '75e263b84b5b4151848c1384b46c55cd';
  static const String baseUrl = 'https://api.spoonacular.com';

  // Mock Data - API কাজ না করা পর্যন্ত
  List<Recipe> _getMockRecipes() {
    return [
      Recipe(
        id: 1,
        title: 'Chicken Biryani',
        image: 'https://images.unsplash.com/photo-1563379091339-03b21f4a2f47?w=500',
        readyInMinutes: 45,
        servings: 4,
        summary: 'Delicious Indian rice dish with chicken and spices',
        extendedIngredients: [
          {'original': 'Chicken 500g'},
          {'original': 'Basmati rice 2 cups'},
          {'original': 'Onions 2 large'},
          {'original': 'Yogurt 1 cup'},
          {'original': 'Biryani masala 2 tbsp'},
        ],
        instructions: 'Cook chicken with spices. Layer with rice. Dum cook for 20 mins.',
      ),
      Recipe(
        id: 2,
        title: 'Vegetable Pasta',
        image: 'https://images.unsplash.com/photo-1563379926898-05f4575a45d8?w=500',
        readyInMinutes: 25,
        servings: 3,
        summary: 'Healthy pasta with fresh vegetables',
        extendedIngredients: [
          {'original': 'Pasta 200g'},
          {'original': 'Bell peppers 2'},
          {'original': 'Tomatoes 3'},
          {'original': 'Garlic 4 cloves'},
          {'original': 'Olive oil 2 tbsp'},
        ],
        instructions: 'Boil pasta. Sauté vegetables. Mix and serve.',
      ),
      Recipe(
        id: 3,
        title: 'Chocolate Cake',
        image: 'https://images.unsplash.com/photo-1563379789860-96f32c2d2b5a?w=500',
        readyInMinutes: 60,
        servings: 8,
        summary: 'Rich and moist chocolate cake',
        extendedIngredients: [
          {'original': 'Flour 2 cups'},
          {'original': 'Cocoa powder 3/4 cup'},
          {'original': 'Sugar 2 cups'},
          {'original': 'Eggs 3'},
          {'original': 'Butter 1 cup'},
        ],
        instructions: 'Mix dry ingredients. Add wet ingredients. Bake at 350°F for 30 mins.',
      ),
      Recipe(
        id: 4,
        title: 'Fresh Salad Bowl',
        image: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500',
        readyInMinutes: 15,
        servings: 2,
        summary: 'Healthy fresh salad with lemon dressing',
        extendedIngredients: [
          {'original': 'Lettuce 1 cup'},
          {'original': 'Cucumber 1'},
          {'original': 'Cherry tomatoes 10'},
          {'original': 'Olive oil 1 tbsp'},
          {'original': 'Lemon juice 1 tbsp'},
        ],
        instructions: 'Chop vegetables. Mix with dressing. Serve fresh.',
      ),
      Recipe(
        id: 5,
        title: 'Beef Burger',
        image: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',
        readyInMinutes: 30,
        servings: 2,
        summary: 'Juicy beef burger with cheese',
        extendedIngredients: [
          {'original': 'Beef patty 2'},
          {'original': 'Burger buns 2'},
          {'original': 'Cheese slices 2'},
          {'original': 'Lettuce'},
          {'original': 'Tomato slices'},
        ],
        instructions: 'Grill patties. Toast buns. Assemble burger.',
      ),
    ];
  }

  Future<List<Recipe>> getRandomRecipes({int number = 10}) async {
    try {
      print('🔄 Trying to fetch from API...');

      final response = await http.get(
        Uri.parse('$baseUrl/recipes/random?apiKey=$apiKey&number=$number'),
      ).timeout(const Duration(seconds: 15));

      print('📡 API Status Code: ${response.statusCode}');
      print('📡 API Response Body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['recipes'] != null && data['recipes'].isNotEmpty) {
          List<Recipe> recipes = [];
          for (var recipeJson in data['recipes']) {
            try {
              recipes.add(Recipe.fromJson(recipeJson));
            } catch (e) {
              print('❌ Error parsing recipe: $e');
            }
          }

          if (recipes.isNotEmpty) {
            print('✅ API Success: ${recipes.length} recipes loaded');
            return recipes;
          }
        }
      } else if (response.statusCode == 401) {
        print('❌ Invalid API Key! Please check your API key.');
      } else if (response.statusCode == 402) {
        print('❌ API Limit exceeded! Using mock data.');
      } else {
        print('⚠️ API returned ${response.statusCode}, using mock data');
      }

      print('⚠️ Falling back to mock data');
      return _getMockRecipes();

    } catch (e) {
      print('❌ API Error Details: $e');
      print('⚠️ Using mock data instead');
      return _getMockRecipes();
    }
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    if (query.isEmpty) {
      return getRandomRecipes();
    }

    try {
      print('🔍 Searching for: $query');

      final response = await http.get(
        Uri.parse('$baseUrl/recipes/complexSearch?apiKey=$apiKey&query=$query&addRecipeInformation=true&number=20'),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['results'] != null && data['results'].isNotEmpty) {
          List<Recipe> recipes = [];
          for (var recipeJson in data['results']) {
            try {
              recipes.add(Recipe.fromJson(recipeJson));
            } catch (e) {
              print('❌ Error parsing search result: $e');
            }
          }

          if (recipes.isNotEmpty) {
            print('✅ Search Success: ${recipes.length} recipes found');
            return recipes;
          }
        }
      }

      print('⚠️ Search API failed, filtering mock data');
      final mockResults = _getMockRecipes()
          .where((recipe) =>
          recipe.title.toLowerCase().contains(query.toLowerCase()))
          .toList();

      return mockResults.isEmpty ? _getMockRecipes() : mockResults;

    } catch (e) {
      print('❌ Search Error: $e');
      final mockResults = _getMockRecipes()
          .where((recipe) =>
          recipe.title.toLowerCase().contains(query.toLowerCase()))
          .toList();

      return mockResults.isEmpty ? _getMockRecipes() : mockResults;
    }
  }
}