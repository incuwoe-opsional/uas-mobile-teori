
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/pokemon.dart';

class FavoriteService {
  static const String _key = 'favorite_pokemon';

  // Mengambil daftar Pokémon favorit
  static Future<List<Pokemon>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getStringList(_key) ?? [];

    return savedData.map((item) {
      final data = jsonDecode(item) as Map<String, dynamic>;

      return Pokemon(
        id: data['id'] as int,
        name: data['name'] as String,
        url: data['url'] as String,
      );
    }).toList();
  }

  // Memeriksa apakah Pokémon sudah menjadi favorit
  static Future<bool> isFavorite(int id) async {
    final favorites = await getFavorites();

    return favorites.any((pokemon) => pokemon.id == id);
  }

  // Menambah atau menghapus Pokémon favorit
  static Future<void> toggleFavorite(Pokemon pokemon) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    final exists = favorites.any(
          (item) => item.id == pokemon.id,
    );

    if (exists) {
      favorites.removeWhere(
            (item) => item.id == pokemon.id,
      );
    } else {
      favorites.add(pokemon);
    }

    final savedData = favorites.map((item) {
      return jsonEncode({
        'id': item.id,
        'name': item.name,
        'url': item.url,
      });
    }).toList();

    await prefs.setStringList(_key, savedData);
  }

  // Menghapus Pokémon dari daftar favorit
  static Future<void> removeFavorite(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    favorites.removeWhere(
          (pokemon) => pokemon.id == id,
    );

    final savedData = favorites.map((item) {
      return jsonEncode({
        'id': item.id,
        'name': item.name,
        'url': item.url,
      });
    }).toList();

    await prefs.setStringList(_key, savedData);
  }
}
