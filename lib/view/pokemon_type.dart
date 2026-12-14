
import 'package:flutter/material.dart';
import '../model/pokemon.dart';
import '../viewmodel/fetchpokemon.dart';
import 'pokemon_detail.dart';

class PokemonTypePage extends StatefulWidget {
  const PokemonTypePage({super.key});

  @override
  State<PokemonTypePage> createState() =>
      _PokemonTypePageState();
}

class _PokemonTypePageState extends State<PokemonTypePage> {
  // Daftar tipe Pokémon
  final List<String> types = [
    'normal',
    'fire',
    'water',
    'electric',
    'grass',
    'ice',
    'fighting',
    'poison',
    'ground',
    'flying',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'dark',
    'steel',
    'fairy',
  ];

  String selectedType = 'fire';

  late Future<List<Pokemon>> pokemonFuture;

  @override
  void initState() {
    super.initState();

    // Menampilkan Pokémon tipe Fire saat halaman dibuka
    pokemonFuture =
        FetchPokemon.fetchPokemonByType(selectedType);
  }

  // Mengambil Pokémon sesuai tipe yang dipilih
  void selectType(String type) {
    setState(() {
      selectedType = type;
      pokemonFuture = FetchPokemon.fetchPokemonByType(type);
    });
  }

  String capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  // Membuka halaman detail Pokémon
  void openDetail(Pokemon pokemon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PokemonDetailPage(pokemon: pokemon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        title: const Text(
          'Pokémon Berdasarkan Tipe',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFDC345A),
        foregroundColor: Colors.white,
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Judul halaman
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Tipe Pokémon',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Temukan Pokémon berdasarkan tipe yang kamu suka.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // Daftar pilihan tipe
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              itemCount: types.length,
              itemBuilder: (context, index) {
                final type = types[index];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(capitalize(type)),
                    selected: selectedType == type,
                    selectedColor:
                    const Color(0xFFFFC7D3),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selectedType == type
                          ? const Color(0xFFDC345A)
                          : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) {
                      selectType(type);
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Judul hasil berdasarkan tipe
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Text(
              'Pokémon Tipe ${capitalize(selectedType)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Menampilkan hasil API
          Expanded(
            child: FutureBuilder<List<Pokemon>>(
              future: pokemonFuture,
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
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            size: 50,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat Pokémon.\n'
                                '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              selectType(selectedType);
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final pokemons = snapshot.data ?? [];

                if (pokemons.isEmpty) {
                  return const Center(
                    child: Text(
                      'Tidak ada Pokémon ditemukan.',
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
                  itemCount: pokemons.length,
                  itemBuilder: (context, index) {
                    final pokemon = pokemons[index];

                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => openDetail(pokemon),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE0E6),
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '#${pokemon.id.toString().padLeft(3, '0')}',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            Expanded(
                              child: Image.network(
                                pokemon.imageUrl,
                                fit: BoxFit.contain,
                                loadingBuilder: (
                                    context,
                                    child,
                                    loadingProgress,
                                    ) {
                                  if (loadingProgress == null) {
                                    return child;
                                  }

                                  return const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  );
                                },
                                errorBuilder: (
                                    context,
                                    error,
                                    stackTrace,
                                    ) {
                                  return const Icon(
                                    Icons.catching_pokemon,
                                    size: 65,
                                    color: Colors.black38,
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              pokemon.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              capitalize(selectedType),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
