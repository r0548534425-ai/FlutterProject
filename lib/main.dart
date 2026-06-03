import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(RecipeRadarApp());
}

class RecipeRadarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Radar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFBFBFB),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: RecipeSearchHome(),
    );
  }
}

class RecipeSearchHome extends StatefulWidget {
  @override
  State<RecipeSearchHome> createState() => _RecipeSearchHomeState();
}

class _RecipeSearchHomeState extends State<RecipeSearchHome> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _recipesList = [];
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _fetchRecipes(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final url = Uri.parse(
        'https://www.themealdb.com/api/json/v1/1/search.php?s=$cleanQuery');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _recipesList = data['meals'] ?? [];
        });
      } else {
        setState(() {
          _errorMessage = 'שגיאת שרת (${response.statusCode})';
          _recipesList = [];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'החיבור נכשל. נא לבדוק את החיבור לרשת.';
        _recipesList = [];
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Culinary Corner',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _searchController,
                onSubmitted: _fetchRecipes,
                decoration: InputDecoration(
                  hintText: 'Search recipes (e.g., pasta, cake)...',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Colors.deepOrange),
                    onPressed: () => _fetchRecipes(_searchController.text),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage.isNotEmpty
                      ? Center(
                          child: Text(_errorMessage,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 16)))
                      : _recipesList.isEmpty &&
                              _searchController.text.isNotEmpty
                          ? Center(
                              child: Text(
                                  'No results found for "${_searchController.text}".',
                                  style: const TextStyle(color: Colors.grey)))
                          : _recipesList.isEmpty
                              ? const Center(
                                  child: Text('Type a dish name to begin!',
                                      style: TextStyle(color: Colors.grey)))
                              : ListView.builder(
                                  itemCount: _recipesList.length,
                                  itemBuilder: (context, index) {
                                    final item = _recipesList[index];
                                    return Card(
                                      elevation: 1,
                                      color: Colors.white,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 8),
                                        leading: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: Image.network(
                                            item['strMealThumb'] ?? '',
                                            width: 55,
                                            height: 55,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(Icons.fastfood,
                                                    size: 30),
                                          ),
                                        ),
                                        title: Text(
                                          item['strMeal'] ?? '',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                        subtitle: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Text(
                                            '${item['strCategory'] ?? ''} • ${item['strArea'] ?? ''}',
                                            style: TextStyle(
                                                color: Colors.grey.shade600),
                                          ),
                                        ),
                                        trailing: const Icon(
                                            Icons.chevron_right,
                                            color: Colors.grey),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  RecipeDetailScreen(
                                                      recipeData: item),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends StatelessWidget {
  final Map<String, dynamic> recipeData;

  const RecipeDetailScreen({required this.recipeData});

  List<String> _parseIngredients() {
    final List<String> lines = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = recipeData['strIngredient$i'];
      final measure = recipeData['strMeasure$i'];

      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        final measurePrefix =
            (measure != null && measure.toString().trim().isNotEmpty)
                ? '${measure.toString().trim()} '
                : '';
        lines.add('$measurePrefix${ingredient.toString().trim()}');
      }
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final ingredients = _parseIngredients();

    return Scaffold(
      appBar: AppBar(
        title: Text(recipeData['strMeal'] ?? 'Recipe Details'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  recipeData['strMealThumb'] ?? '',
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, size: 60),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Ingredients',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...ingredients.map((line) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: Row(
                    children: [
                      const Icon(Icons.lens, size: 8, color: Colors.deepOrange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(
                              fontSize: 16, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                )),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Divider(thickness: 1),
            ),
            const Text(
              'Instructions',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              recipeData['strInstructions'] ?? 'No instructions available.',
              style: const TextStyle(
                  fontSize: 16, height: 1.5, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
