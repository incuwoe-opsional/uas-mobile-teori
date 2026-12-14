
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../model/pokemon.dart';

class FetchPokemon {
  static const Duration _timeout = Duration(seconds: 20);

  // Mengambil daftar 151 Pokémon
  static Future<List<Pokemon>> fetchPokemonList() async {
    final uri = Uri.https(
      'pokeapi.co',
      '/api/v2/pokemon/',
      {
        'limit': '151',
        'offset': '0',
      },
    );

    try {
      final response = await http.get(uri).timeout(_timeout);

      debugPrint('POKEMON STATUS: ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil daftar Pokémon: ${response.statusCode}',
        );
      }

      final data =
      jsonDecode(response.body) as Map<String, dynamic>;

      final results = data['results'] as List? ?? [];

      final pokemonList = results
          .whereType<Map<String, dynamic>>()
          .map((item) => Pokemon.fromJson(item))
          .where((pokemon) => pokemon.id > 0)
          .toList();

      debugPrint('JUMLAH POKEMON: ${pokemonList.length}');

      return pokemonList;
    } catch (e) {
      debugPrint('ERROR POKEMON LIST: $e');
      rethrow;
    }
  }

  // Mengambil detail Pokémon berdasarkan ID
  static Future<Map<String, dynamic>> fetchPokemonDetail(
      int id,
      ) async {
    final uri = Uri.https(
      'pokeapi.co',
      '/api/v2/pokemon/$id/',
    );

    final response = await http.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil detail Pokémon: ${response.statusCode}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Mengambil daftar Pokémon berdasarkan tipe
  static Future<List<Pokemon>> fetchPokemonByType(
      String type,
      ) async {
    final uri = Uri.https(
      'pokeapi.co',
      '/api/v2/type/$type/',
    );

    try {
      final response = await http.get(uri).timeout(_timeout);

      debugPrint('TYPE STATUS: ${response.statusCode}');
      debugPrint('TYPE DIPILIH: $type');

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil Pokémon berdasarkan tipe: '
              '${response.statusCode}',
        );
      }

      final data =
      jsonDecode(response.body) as Map<String, dynamic>;

      final results = data['pokemon'] as List? ?? [];

      // Menghindari data Pokémon yang duplikat
      final Map<int, Pokemon> uniquePokemon = {};

      for (final item in results) {
        if (item is! Map) continue;

        final pokemonData = item['pokemon'];

        if (pokemonData is! Map) continue;

        final pokemon = Pokemon.fromJson(
          Map<String, dynamic>.from(pokemonData),
        );

        if (pokemon.id > 0) {
          uniquePokemon[pokemon.id] = pokemon;
        }
      }

      final pokemonList = uniquePokemon.values.toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      debugPrint(
        'JUMLAH POKEMON TIPE $type: ${pokemonList.length}',
      );

      return pokemonList;
    } catch (e) {
      debugPrint('ERROR POKEMON TYPE: $e');
      rethrow;
    }
  }
}
