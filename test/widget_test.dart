import 'package:flutter_test/flutter_test.dart';
import 'package:tarif_onerici_app/models/recipe.dart';
import 'package:tarif_onerici_app/providers/material_provider.dart';

void main() {
  test('Trims ingredients and skips duplicates without notifying twice', () {
    final ingredients = MaterialProvider();
    addTearDown(ingredients.dispose);
    var changes = 0;
    ingredients.addListener(() => changes++);
    ingredients.addMaterial('  Domates ');
    ingredients.addMaterial('domates');
    expect(ingredients.selectedMaterials.single.name, 'Domates');
    expect(changes, 1);
    ingredients.removeMaterial(ingredients.selectedMaterials.single);
    expect(ingredients.selectedMaterials, isEmpty);
    expect(changes, 2);
  });

  test('Maps TheMealDB search fields into a recipe', () {
    final recipe = Recipe.fromJson({
      'idMeal': '42',
      'strMeal': 'Mercimek',
      'strMealThumb': 'soup.jpg',
    });
    expect(recipe.id, '42');
    expect(recipe.name, 'Mercimek');
    expect(recipe.imageUrl, 'soup.jpg');
  });

  test('Keeps a recipe displayable when optional data is missing', () {
    final recipe = Recipe.fromJson({'idMeal': '42'});
    expect(recipe.name, 'İsimsiz');
    expect(recipe.imageUrl, isEmpty);
  });
}
