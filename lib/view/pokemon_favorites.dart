
import 'package:flutter/material.dart';
import '../model/pokemon.dart';
import '../viewmodel/favorite_service.dart';
import 'pokemon_detail.dart';

class PokemonFavoritesPage extends StatefulWidget {
  const PokemonFavoritesPage({super.key});

  @override
  State<PokemonFavoritesPage> createState() =>
      _PokemonFavoritesPageState();
}

class _PokemonFavoritesPageState
    extends State<PokemonFavoritesPage> {
  late Future<List<Pokemon>> favoritesFuture;

  @override
  void initState() {
    super.initState();
    favoritesFuture = FavoriteService.getFavorites();
  }

  void reloadFavorites() {
    setState(() {
      favoritesFuture = FavoriteService.getFavorites();
    });
  }

  Future<void> openDetail(Pokemon pokemon) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PokemonDetailPage(pokemon: pokemon),
      ),
    );

    if (!mounted) return;
    reloadFavorites();
  }

  Future<void> deleteFavorite(int id) async {
    await FavoriteService.removeFavorite(id);

    if (!mounted) return;

    reloadFavorites();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pokémon dihapus dari favorit'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text(
          'Pokémon Favorit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFDC345A),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Pokemon>>(
        future: favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFDC345A),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat favorit: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final favorites = snapshot.data ?? [];

          if (favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada Pokémon favorit',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Tambahkan Pokémon melalui halaman detail.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final pokemon = favorites[index];

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => openDetail(pokemon),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0E6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${pokemon.id.toString().padLeft(3, '0')}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus favorit',
                            onPressed: () =>
                                deleteFavorite(pokemon.id),
                            icon: const Icon(
                              Icons.favorite,
                              color: Color(0xFFDC345A),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Image.network(
                          pokemon.imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder:
                              (context, error, stackTrace) {
                            return const Icon(
                              Icons.catching_pokemon,
                              size: 65,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pokemon.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Text(
                        'Pokémon Favorit',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
