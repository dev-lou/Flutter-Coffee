import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/drink_model.dart';
import '../data/drinks_data.dart';

// Hardcoded drinks — no database needed for display data
final drinksProvider = Provider<List<DrinkModel>>((ref) {
  return DrinkData.drinks;
});

final featuredDrinksProvider = Provider<List<DrinkModel>>((ref) {
  return DrinkData.featured;
});

final drinksByCategoryProvider = Provider.family<List<DrinkModel>, String>((
  ref,
  category,
) {
  return DrinkData.byCategory(category);
});

final activeDrinkIndexProvider = StateProvider<int>((ref) => 0);

final selectedSizeProvider = StateProvider<String>((ref) => 'M');

final selectedCategoryProvider = StateProvider<String>((ref) => 'all');
