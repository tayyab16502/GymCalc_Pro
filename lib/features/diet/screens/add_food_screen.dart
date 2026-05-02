import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../../../models/food_item_entity.dart';
import '../../../../models/meal_log_entity.dart';
import 'diet_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../analytics/screens/analytics_screen.dart';

final recentFoodsProvider = FutureProvider<List<FoodItemEntity>>((ref) async {
  final db = ref.watch(localDbProvider);
  return await db.getRecentFoods();
});

class AddFoodScreen extends ConsumerStatefulWidget {
  final String mealType;
  const AddFoodScreen({super.key, required this.mealType});

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<FoodItemEntity> _searchResults = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  Timer? _debounce;

  final String _usdaApiKey = 'KjEboUsOAyBeiaF4UqRXa6shNGcraKv5trLki2Pb';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (query.trim().isNotEmpty) {
        _searchFood(query);
      }
    });
  }

  Future<void> _searchFood(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _searchResults = [];
      if (_tabController.index != 1) {
        _tabController.animateTo(1);
      }
    });

    try {
      final usdaUrl = Uri.parse('https://api.nal.usda.gov/fdc/v1/foods/search?api_key=$_usdaApiKey&query=$query&pageSize=15');
      final usdaResponse = await http.get(usdaUrl);

      List<FoodItemEntity> results = [];

      if (usdaResponse.statusCode == 200) {
        final usdaData = json.decode(usdaResponse.body);
        final List foods = usdaData['foods'] ?? [];

        for (var f in foods) {
          final List nutrients = f['foodNutrients'] ?? [];

          double getNutrient(int id) {
            final n = nutrients.firstWhere((element) => element['nutrientId'] == id, orElse: () => null);
            return n != null ? (n['value'] ?? 0).toDouble() : 0.0;
          }

          results.add(FoodItemEntity()
            ..name = f['description'] ?? 'Unknown'
            ..barcode = f['gtinUpc']
            ..servingSize = '100g'
            ..calories = getNutrient(1008)
            ..protein = getNutrient(1003)
            ..carbs = getNutrient(1005)
            ..sugars = getNutrient(2000)
            ..fiber = getNutrient(1079)
            ..fat = getNutrient(1004)
            ..saturatedFat = getNutrient(1258)
            ..transFat = getNutrient(1257)
            ..sodium = getNutrient(1093)
            ..cholesterol = getNutrient(1253)
            ..category = 'USDA API'
            ..isCustom = false
          );
        }
      }

      if (results.isEmpty) {
        final offUrl = Uri.parse('https://world.openfoodfacts.org/cgi/search.pl?search_terms=$query&search_simple=1&action=process&json=1&page_size=10');
        final offResponse = await http.get(offUrl);

        if (offResponse.statusCode == 200) {
          final offData = json.decode(offResponse.body);
          final List products = offData['products'] ?? [];

          for (var p in products) {
            final nutriments = p['nutriments'] ?? {};
            results.add(FoodItemEntity()
              ..name = p['product_name'] ?? 'Unknown Product'
              ..barcode = p['code']
              ..servingSize = '100g'
              ..calories = (nutriments['energy-kcal_100g'] ?? 0).toDouble()
              ..protein = (nutriments['proteins_100g'] ?? 0).toDouble()
              ..carbs = (nutriments['carbohydrates_100g'] ?? 0).toDouble()
              ..sugars = (nutriments['sugars_100g'] ?? 0).toDouble()
              ..fiber = (nutriments['fiber_100g'] ?? 0).toDouble()
              ..fat = (nutriments['fat_100g'] ?? 0).toDouble()
              ..saturatedFat = (nutriments['saturated-fat_100g'] ?? 0).toDouble()
              ..transFat = (nutriments['trans-fat_100g'] ?? 0).toDouble()
              ..sodium = (nutriments['sodium_100g'] ?? 0).toDouble()
              ..cholesterol = (nutriments['cholesterol_100g'] ?? 0).toDouble()
              ..category = 'OpenFoodFacts API'
              ..isCustom = false
            );
          }
        }
      }

      setState(() {
        _searchResults = results;
      });

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Search failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _scanBarcode() async {
    final scannedCode = await context.push('/barcode-scanner');

    if (scannedCode != null && scannedCode is String && scannedCode.isNotEmpty) {
      setState(() {
        _isLoading = true;
        _hasSearched = true;
        _searchController.text = scannedCode;
        _searchResults = [];
        _tabController.index = 1;
      });

      try {
        final url = Uri.parse('https://world.openfoodfacts.org/api/v0/product/$scannedCode.json');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['status'] == 1 && data['product'] != null) {
            final p = data['product'];
            final nutriments = p['nutriments'] ?? {};

            final food = FoodItemEntity()
              ..name = p['product_name'] ?? 'Unknown Product ($scannedCode)'
              ..barcode = p['code'] ?? scannedCode
              ..servingSize = '100g'
              ..calories = (nutriments['energy-kcal_100g'] ?? 0).toDouble()
              ..protein = (nutriments['proteins_100g'] ?? 0).toDouble()
              ..carbs = (nutriments['carbohydrates_100g'] ?? 0).toDouble()
              ..sugars = (nutriments['sugars_100g'] ?? 0).toDouble()
              ..fiber = (nutriments['fiber_100g'] ?? 0).toDouble()
              ..fat = (nutriments['fat_100g'] ?? 0).toDouble()
              ..saturatedFat = (nutriments['saturated-fat_100g'] ?? 0).toDouble()
              ..transFat = (nutriments['trans-fat_100g'] ?? 0).toDouble()
              ..sodium = (nutriments['sodium_100g'] ?? 0).toDouble()
              ..cholesterol = (nutriments['cholesterol_100g'] ?? 0).toDouble()
              ..category = 'Barcode Scanned'
              ..isCustom = false;

            setState(() {
              _searchResults = [food];
            });
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Food not found in database for this barcode.')));
            }
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load barcode data: $e')));
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _showFoodDetailsAndSave(FoodItemEntity food) {
    bool isLiquid = food.category.toLowerCase().contains('beverage') ||
        food.category.toLowerCase().contains('drink') ||
        food.category.toLowerCase().contains('liquid') ||
        food.name.toLowerCase().contains('juice') ||
        food.name.toLowerCase().contains('milk') ||
        food.name.toLowerCase().contains('water') ||
        food.name.toLowerCase().contains('soda') ||
        food.name.toLowerCase().contains('cola');

    String selectedUnit = isLiquid ? 'ml' : 'g';
    double quantity = 1.0;
    double weightPerUnit = 100.0;

    TextEditingController qtyController = TextEditingController(text: '1');
    TextEditingController weightController = TextEditingController(text: '100');

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: context.bg,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) {
          return StatefulBuilder(
              builder: (context, setModalState) {
                double totalWeight = quantity * weightPerUnit;
                double multiplier = totalWeight / 100;

                return Padding(
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(food.name, style: TextStyle(color: context.text, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Total: ${totalWeight.toStringAsFixed(0)}$selectedUnit | ${(food.calories * multiplier).toStringAsFixed(0)} kcal', style: TextStyle(color: context.primary, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMacroColumn('Carbs', food.carbs * multiplier, const Color(0xFF2196F3)),
                          _buildMacroColumn('Protein', food.protein * multiplier, const Color(0xFF4CAF50)),
                          _buildMacroColumn('Fat', food.fat * multiplier, const Color(0xFFFFC107)),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Quantity (Pcs/Glass)', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
                                  child: TextField(
                                    controller: qtyController,
                                    keyboardType: TextInputType.number,
                                    style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                                    onChanged: (val) {
                                      setModalState(() {
                                        quantity = double.tryParse(val) ?? 0;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Weight per unit ($selectedUnit)', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
                                  child: TextField(
                                    controller: weightController,
                                    keyboardType: TextInputType.number,
                                    style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                                    onChanged: (val) {
                                      setModalState(() {
                                        weightPerUnit = double.tryParse(val) ?? 0;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (totalWeight <= 0) return;
                            final db = ref.read(localDbProvider);
                            final savedFood = await db.saveFoodItem(food);

                            final log = MealLogEntity()
                              ..date = DateTime.now()
                              ..mealType = widget.mealType
                              ..quantityMultiplier = multiplier
                              ..totalCalories = savedFood.calories * multiplier
                              ..totalProtein = savedFood.protein * multiplier
                              ..totalCarbs = savedFood.carbs * multiplier
                              ..totalFat = savedFood.fat * multiplier;

                            log.foodItem.value = savedFood;
                            await db.saveMealLog(log);

                            DateTime now = DateTime.now();
                            DateTime today = DateTime(now.year, now.month, now.day);

                            ref.refresh(dailyMealsProvider(today));
                            ref.refresh(recentFoodsProvider);
                            ref.refresh(todayFoodCaloriesProvider);
                            ref.refresh(todayMacrosProvider);
                            ref.refresh(todayHomeMealsProvider);
                            ref.refresh(analyticsMealsProvider);

                            if (mounted) {
                              context.pop();
                              context.pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('LOG TO ${widget.mealType.toUpperCase()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              }
          );
        }
    );
  }

  Widget _buildMacroColumn(String title, double amount, Color color) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: context.textSecondary, fontSize: 14)),
        const SizedBox(height: 4),
        Text('${amount.toStringAsFixed(1)}g', style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildFoodList(List<FoodItemEntity> foods, String emptyMessage) {
    if (foods.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_hasSearched ? Icons.search_off : Icons.search, size: 64, color: context.surface),
              const SizedBox(height: 16),
              Text(emptyMessage, textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary, fontSize: 16)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: foods.length,
      itemBuilder: (context, index) {
        final food = foods[index];
        if (food.calories == 0 && food.protein == 0) return const SizedBox.shrink();

        bool isLiquid = food.category.toLowerCase().contains('beverage') ||
            food.category.toLowerCase().contains('drink') ||
            food.category.toLowerCase().contains('liquid') ||
            food.name.toLowerCase().contains('juice') ||
            food.name.toLowerCase().contains('milk') ||
            food.name.toLowerCase().contains('water') ||
            food.name.toLowerCase().contains('soda') ||
            food.name.toLowerCase().contains('cola');
        String unitLabel = isLiquid ? 'ml' : 'g';

        return GestureDetector(
          onTap: () => _showFoodDetailsAndSave(food),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: context.primary.withOpacity(0.1))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(food.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.text, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Per 100 $unitLabel', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${food.calories.toStringAsFixed(0)} kcal', style: TextStyle(color: context.primary, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('C:${food.carbs.toStringAsFixed(0)} P:${food.protein.toStringAsFixed(0)} F:${food.fat.toStringAsFixed(0)}', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recentFoodsAsync = ref.watch(recentFoodsProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.text),
          onPressed: () => context.pop(),
        ),
        title: Text('Add to ${widget.mealType}', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: context.primary,
          labelColor: context.primary,
          unselectedLabelColor: context.textSecondary,
          tabs: const [
            Tab(text: 'Recent'),
            Tab(text: 'Search DB'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: context.text),
                      textInputAction: TextInputAction.search,
                      onChanged: _onSearchChanged,
                      onSubmitted: _searchFood,
                      decoration: InputDecoration(
                        hintText: 'Search food (e.g. Chicken)',
                        hintStyle: TextStyle(color: context.textSecondary),
                        prefixIcon: Icon(Icons.search, color: context.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                          icon: Icon(Icons.clear, color: context.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchResults = [];
                              _hasSearched = false;
                            });
                          },
                        )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _scanBarcode,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: context.primary, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.qr_code_scanner, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                recentFoodsAsync.when(
                  data: (foods) => _buildFoodList(foods, 'No recent foods logged yet.'),
                  loading: () => Center(child: CircularProgressIndicator(color: context.primary)),
                  error: (_, __) => const Center(child: Text('Error loading recent foods', style: TextStyle(color: Colors.redAccent))),
                ),
                _isLoading
                    ? Center(child: CircularProgressIndicator(color: context.primary))
                    : _buildFoodList(
                    _searchResults,
                    _hasSearched
                        ? 'No product found in the global database for this item.'
                        : 'Search for a food or scan a barcode.'
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}