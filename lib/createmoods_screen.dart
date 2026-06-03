import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'model/herodata.dart';
import 'services/heroapi_connection.dart';

class CreateMoodsScreen extends StatefulWidget {
  static const String id = 'createmoods_screen';
  const CreateMoodsScreen({super.key});

  @override
  State<CreateMoodsScreen> createState() => _CreateMoodsScreenState();
}

class _CreateMoodsScreenState extends State<CreateMoodsScreen> {
  Future<HeroData>? getHeroData;

  String heroNameToSearch = '';
  String namaHero = '';
  String imgHero = '';
  int selectedIndex = -1;
  String moodsText = '';

  final TextEditingController _moodsController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  final DatabaseReference _dbRef =
      FirebaseDatabase.instance.ref().child('moods');

  @override
  void dispose() {
    _moodsController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> saveMoods() async {
    if (namaHero.isEmpty) {
      _showSnackbar('Pilih hero dulu ya! 🦸', isError: true);
      return;
    }
    if (moodsText.trim().isEmpty) {
      _showSnackbar('Tulis moods kamu dulu! 💭', isError: true);
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final safeEmail = user.email!.replaceAll('.', ',');

      await _dbRef.child(safeEmail).set({
        'namahero': namaHero,
        'urlhero': imgHero,
        'moodstext': moodsText.trim(),
        'updatedat': DateTime.now().millisecondsSinceEpoch,
      });

      _showSnackbar('Moods berhasil disimpan! ✨', isError: false);

      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showSnackbar('Gagal menyimpan. Coba lagi.', isError: true);
      print('Error simpan: $e');
    }
  }

  void _showSnackbar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.red.shade700 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF70191D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF970A12),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white60),
        title: const Text(
          'PILIH HEROMU',
          style: TextStyle(
            fontFamily: 'serif',
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          // ===== SEARCH BAR =====
          Container(
            color: const Color(0xFF970A12),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              cursorColor: const Color(0xFFFECD6D),
              decoration: InputDecoration(
                hintText: 'Cari nama hero... (contoh: batman)',
                hintStyle: const TextStyle(
                    color: Colors.white30, fontSize: 14),
                prefixIcon: const Icon(Icons.search,
                    color: Colors.white30, size: 22),
                suffixIcon: heroNameToSearch.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close,
                            color: Colors.white30, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            heroNameToSearch = '';
                            getHeroData = null;
                            selectedIndex = -1;
                            namaHero = '';
                            imgHero = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 14),
              ),
              onChanged: (value) {
                setState(() {
                  heroNameToSearch = value;
                  selectedIndex = -1;
                  namaHero = '';
                  imgHero = '';
                  if (value.trim().length >= 2) {
                    getHeroData =
                        HeroApiConnection(heroName: value.trim())
                            .getData();
                  } else {
                    getHeroData = null;
                  }
                });
              },
            ),
          ),

          // ===== INFO HERO YANG DIPILIH =====
          if (namaHero.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFECD6D).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFFFECD6D).withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: Color(0xFFFECD6D), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Dipilih: $namaHero',
                    style: const TextStyle(
                      color: Color(0xFFFECD6D),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

          // ===== DAFTAR HERO (FutureBuilder sesuai panduan PDF) =====
          Expanded(
            child: FutureBuilder<HeroData>(
              future: getHeroData,
              builder: (context, AsyncSnapshot<HeroData> snapshot) {
                if (getHeroData == null) {
                  return _buildEmptyState();
                }

                if (snapshot.hasData) {
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        16, 10, 16, 100),
                    itemCount:
                        snapshot.data?.results.length ?? 0,
                    itemBuilder: (context, index) {
                      var heroesData =
                          snapshot.data!.results[index];
                      final isSelected =
                          selectedIndex == index;

                      return Column(
                        children: [
                          InkWell(
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              setState(() {
                                selectedIndex = index;
                                namaHero =
                                    heroesData.name ?? '';
                                imgHero =
                                    heroesData.img ?? '';
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(
                                  milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFFECD6D)
                                        .withOpacity(0.12)
                                    : const Color(0xFF970A12),
                                borderRadius:
                                    BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(
                                          0xFFFECD6D)
                                      : Colors.white12,
                                  width:
                                      isSelected ? 1.5 : 0.5,
                                ),
                              ),
                              padding:
                                  const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  // ===== GAMBAR HERO dari API =====
                                  // Sesuai panduan: Image.network(heroesData.img!)
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(
                                            10),
                                    child: heroesData.img !=
                                            null
                                        ? Image.network(
                                            heroesData.img!,
                                            width: 70,
                                            height: 85,
                                            fit: BoxFit.cover,
                                            loadingBuilder:
                                                (context,
                                                    child,
                                                    progress) {
                                              if (progress ==
                                                  null) {
                                                return child;
                                              }
                                              return Container(
                                                width: 70,
                                                height: 85,
                                                color: Colors
                                                    .white10,
                                                child:
                                                    const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Color(
                                                        0xFFFECD6D),
                                                    strokeWidth:
                                                        2,
                                                  ),
                                                ),
                                              );
                                            },
                                            errorBuilder:
                                                (context,
                                                    error,
                                                    stack) {
                                              print(
                                                  'ERROR IMG: $error');
                                              return Container(
                                                width: 70,
                                                height: 85,
                                                color: Colors
                                                    .white10,
                                                child:
                                                    const Icon(
                                                  Icons.person,
                                                  color: Colors
                                                      .white30,
                                                  size: 36,
                                                ),
                                              );
                                            },
                                          )
                                        : Container(
                                            width: 70,
                                            height: 85,
                                            color:
                                                Colors.white10,
                                            child: const Icon(
                                              Icons.person,
                                              color: Colors
                                                  .white30,
                                              size: 36,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 14),

                                  // ===== INFO HERO =====
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                          heroesData.name ??
                                              'Unknown',
                                          style:
                                              const TextStyle(
                                            fontFamily:
                                                'serif',
                                            fontSize: 16,
                                            fontWeight:
                                                FontWeight
                                                    .w700,
                                            color:
                                                Colors.white,
                                          ),
                                        ),
                                        if (heroesData
                                                .biography
                                                ?.publisher !=
                                            null)
                                          Text(
                                            heroesData
                                                .biography!
                                                .publisher!,
                                            style:
                                                const TextStyle(
                                              color: Colors
                                                  .white38,
                                              fontSize: 11,
                                            ),
                                          ),
                                        const SizedBox(
                                            height: 6),
                                        if (heroesData
                                                .biography
                                                ?.alignment !=
                                            null)
                                          Container(
                                            padding: const EdgeInsets
                                                .symmetric(
                                                horizontal: 8,
                                                vertical: 3),
                                            decoration:
                                                BoxDecoration(
                                              color: heroesData
                                                          .biography!
                                                          .alignment ==
                                                      'good'
                                                  ? Colors
                                                      .green
                                                      .withOpacity(
                                                          0.15)
                                                  : Colors.red
                                                      .withOpacity(
                                                          0.15),
                                              borderRadius:
                                                  BorderRadius
                                                      .circular(
                                                          20),
                                            ),
                                            child: Text(
                                              heroesData.biography!
                                                          .alignment ==
                                                      'good'
                                                  ? '🦸 Hero'
                                                  : heroesData.biography!
                                                              .alignment ==
                                                          'bad'
                                                      ? '🦹 Villain'
                                                      : '⚖️ Neutral',
                                              style:
                                                  TextStyle(
                                                fontSize: 10,
                                                color: heroesData
                                                            .biography!
                                                            .alignment ==
                                                        'good'
                                                    ? Colors
                                                        .green
                                                    : Colors
                                                        .red,
                                                fontWeight:
                                                    FontWeight
                                                        .w600,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(
                                            height: 8),
                                        if (heroesData
                                                .powerstats !=
                                            null)
                                          Row(
                                            children: [
                                              _buildStatChip(
                                                  '💪 ${heroesData.powerstats!.strength ?? '?'}'),
                                              const SizedBox(
                                                  width: 6),
                                              _buildStatChip(
                                                  '⚡ ${heroesData.powerstats!.speed ?? '?'}'),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),

                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color:
                                          Color(0xFFFECD6D),
                                      size: 22,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      );
                    },
                  );
                } else {
                  return const Center(
                      child: CircularProgressIndicator(
                    color: Color(0xFFFECD6D),
                  ));
                }
              },
            ),
          ),
        ],
      ),

      // ===== BOTTOM: Input Moods (sesuai panduan PDF) =====
      bottomSheet: Container(
        color: const Color(0xFFD1601F),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Row(
          children: [
            const Text(
              'Moods',
              style: TextStyle(
                fontFamily: 'serif',
                color: Colors.white60,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _moodsController,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13),
                cursorColor: const Color(0xFFFECD6D),
                decoration: InputDecoration(
                  hintText: 'Tulis moods hari ini...',
                  hintStyle: const TextStyle(
                      color: Colors.white30, fontSize: 12),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                ),
                onChanged: (value) => moodsText = value,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: saveMoods,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFECD6D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.send_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🦸', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          const Text(
            'Cari nama heromu di atas',
            style: TextStyle(
              fontFamily: 'serif',
              color: Colors.white38,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'contoh: batman, spider, wonder...',
            style: TextStyle(
                color: Colors.white24, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white54, fontSize: 10),
      ),
    );
  }
}