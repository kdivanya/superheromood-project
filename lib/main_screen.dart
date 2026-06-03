import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'createmoods_screen.dart';
import 'login_screen.dart';
import 'userdisplayname_screen.dart';

class MainScreen extends StatefulWidget {
  static const String id = 'main_screen';
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _auth = FirebaseAuth.instance;
  User? loggedInUser;

  String myDisplayName = 'User';
  String imgProfile =
      'https://www.its.ac.id/aktuaria/wp-content/uploads/sites/100/2018/03/user.png';
  String namaHero = 'superheroname';
  String moodsHero = '.....';

  // Referensi ke node 'moods' di Realtime Database
  final DatabaseReference _dbRef =
      FirebaseDatabase.instance.ref().child('moods');

  @override
  void initState() {
    super.initState();
    getCurrentUser();
  }

  void getCurrentUser() {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        loggedInUser = user;
        myDisplayName = user.displayName?.isNotEmpty == true
            ? user.displayName!
            : 'User';
      });
      streamRealtimeData();
    }
  }

  // Stream data realtime dari Firebase Realtime Database
  void streamRealtimeData() {
    if (loggedInUser == null) return;

    // Email tidak bisa langsung jadi key karena ada titik (.)
    // Jadi titik diganti koma, sama seperti di createmoods_screen
    final safeEmail =
        loggedInUser!.email!.replaceAll('.', ',');

    // onValue akan terpanggil setiap kali data berubah
    _dbRef.child(safeEmail).onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value;

      if (data != null && data is Map) {
        setState(() {
          namaHero = data['namahero'] ?? 'superheroname';
          imgProfile = data['urlhero'] ??
              'https://www.its.ac.id/aktuaria/wp-content/uploads/sites/100/2018/03/user.png';
          moodsHero = data['moodstext'] ?? '.....';
        });
      } else {
        // Data tidak ada, kembalikan ke default
        setState(() {
          namaHero = 'superheroname';
          imgProfile =
              'https://www.its.ac.id/aktuaria/wp-content/uploads/sites/100/2018/03/user.png';
          moodsHero = '.....';
        });
      }
    });
  }

  // Hapus moods dari Realtime Database
  void deleteMoods() async {
    if (loggedInUser == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF970A12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus Moods?',
          style: TextStyle(fontFamily: 'serif',
              color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Moods kamu akan dihapus. Lanjutkan?',
          style: TextStyle(color: Colors.white60),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFECD6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final safeEmail =
          loggedInUser!.email!.replaceAll('.', ',');
      // Hapus node user dari database
      await _dbRef.child(safeEmail).remove();
      // streamRealtimeData() otomatis update UI karena pakai onValue
    }
  }

  void logoutUser() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF970A12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Keluar?',
          style: TextStyle(fontFamily: 'serif',
              color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Yakin mau logout dari Superhero Moods?',
          style: TextStyle(color: Colors.white60),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFECD6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _auth.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, LoginScreen.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF70191D),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 30),

                // ===== FOTO PROFIL HERO =====
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFECD6D),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFFFECD6D).withOpacity(0.25),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      imgProfile,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: const Color(0xFF970A12),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFECD6D),
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stack) {
                        return Container(
                          color: const Color(0xFF970A12),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white24,
                            size: 60,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ===== NAMA USER & HERO =====
                Text(
                  'Helo $myDisplayName,',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'you are $namaHero!',
                  style: TextStyle(fontFamily: 'serif',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFECD6D),
                    letterSpacing: 1,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // ===== CARD MOODS =====
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF970A12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFECD6D).withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('💭',
                              style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            'MOOD HARI INI',
                            style: TextStyle(fontFamily: 'serif',
                              color: Colors.white38,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        moodsHero,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ===== TOMBOL HAPUS MOODS =====
                GestureDetector(
                  onTap: deleteMoods,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.red.withOpacity(0.2)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline,
                            color: Colors.red, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Hapus Moods',
                          style:
                              TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ===== BOTTOM NAV BAR =====
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1601F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavButton(
                        icon: Icons.settings_outlined,
                        label: 'Profile',
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            UserDisplayNameScreen.id,
                          ).whenComplete(() {
                            setState(() => getCurrentUser());
                          });
                        },
                      ),
                      _buildNavButton(
                        icon: Icons.add_circle_outline_rounded,
                        label: 'Moods',
                        isActive: true,
                        onTap: () {
                          Navigator.pushNamed(
                              context, CreateMoodsScreen.id);
                        },
                      ),
                      _buildNavButton(
                        icon: Icons.power_settings_new_rounded,
                        label: 'Keluar',
                        onTap: logoutUser,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive
                ? const Color(0xFFFECD6D)
                : Colors.white38,
            size: 28,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive
                  ? const Color(0xFFFECD6D)
                  : Colors.white38,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}