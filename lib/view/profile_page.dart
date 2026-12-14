
import 'package:flutter/material.dart';
import '../model/pokemon.dart';
import '../viewmodel/auth_service.dart';
import '../viewmodel/favorite_service.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, String>> profileFuture;
  late Future<List<Pokemon>> favoriteFuture;

  @override
  void initState() {
    super.initState();

    profileFuture = AuthService.getProfile();
    favoriteFuture = FavoriteService.getFavorites();
  }

  // Proses logout
  Future<void> logoutUser() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC345A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFDC345A),
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<Map<String, String>>(
        future: profileFuture,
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
            return const Center(
              child: Text('Gagal memuat profil pengguna'),
            );
          }

          final profile = snapshot.data ?? {};

          final name = profile['name'] ?? 'Pengguna';
          final email = profile['email'] ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Foto profil pengguna
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0E6),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          size: 65,
                          color: Color(0xFFDC345A),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'PokéDex User',
                        style: TextStyle(
                          color: Color(0xFFDC345A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Informasi profil
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Informasi Akun',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.person,
                          color: Color(0xFFDC345A),
                        ),
                        title: const Text('Nama Pengguna'),
                        subtitle: Text(name),
                      ),

                      const Divider(height: 1),

                      ListTile(
                        leading: const Icon(
                          Icons.email,
                          color: Color(0xFFDC345A),
                        ),
                        title: const Text('Email'),
                        subtitle: Text(email),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Jumlah Pokémon favorit
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Aktivitas',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Card(
                  elevation: 0,
                  child: FutureBuilder<List<Pokemon>>(
                    future: favoriteFuture,
                    builder: (context, favoriteSnapshot) {
                      final count =
                          favoriteSnapshot.data?.length ?? 0;

                      return ListTile(
                        leading: const Icon(
                          Icons.favorite,
                          color: Color(0xFFDC345A),
                        ),
                        title: const Text(
                          'Pokémon Favorit',
                        ),
                        subtitle: const Text(
                          'Jumlah Pokémon yang disimpan',
                        ),
                        trailing: favoriteSnapshot.connectionState ==
                            ConnectionState.waiting
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          '$count Pokémon',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDC345A),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // Tombol logout
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: logoutUser,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC345A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
