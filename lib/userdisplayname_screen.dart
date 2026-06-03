import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';


class UserDisplayNameScreen extends StatefulWidget {
  static const String id = 'userdisplayname_screen';
  const UserDisplayNameScreen({super.key});

  @override
  State<UserDisplayNameScreen> createState() =>
      _UserDisplayNameScreenState();
}

class _UserDisplayNameScreenState extends State<UserDisplayNameScreen> {
  final _auth = FirebaseAuth.instance;
  final _nameController = TextEditingController();

  User? activeUser;
  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    getCurrentUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void getCurrentUser() {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        activeUser = user;
        // Isi field dengan nama saat ini kalau sudah ada
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          _nameController.text = user.displayName!;
        }
      });
    }
  }

  void submitDisplayName() async {
    final newName = _nameController.text.trim();

    if (newName.isEmpty) {
      setState(() => errorMessage = 'Nama tidak boleh kosong!');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      // Update displayName di Firebase Auth
      await activeUser!.updateDisplayName(newName);

      // Reload supaya data terbaru langsung dipakai
      await activeUser!.reload();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nama berhasil diubah ke "$newName"! 🎉'),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(12),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal mengubah nama. Coba lagi.';
      });
      print('Error update displayName: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: const Color(0xFF70191D),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white60),
          title: Text(
            'PROFILE NAME',
            style: TextStyle(fontFamily: 'serif',
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 30),

                // Avatar placeholder
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFECD6D).withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFFECD6D), width: 2),
                  ),
                  child: const Center(
                    child: Icon(Icons.person_outline_rounded,
                        color: Color(0xFFFECD6D), size: 36),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Set Your Profile Name',
                  style: TextStyle(fontFamily: 'serif',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),

                // Tampilkan nama saat ini
                if (activeUser?.displayName != null &&
                    activeUser!.displayName!.isNotEmpty)
                  Text(
                    'Nama saat ini: ${activeUser!.displayName}',
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 13),
                  ),
                const SizedBox(height: 6),

                Text(
                  'Nama ini akan tampil di halaman utama',
                  style: const TextStyle(color: Colors.white24, fontSize: 12),
                ),
                const SizedBox(height: 36),

                // TextField nama baru
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  cursorColor: const Color(0xFFFECD6D),
                  decoration: InputDecoration(
                    labelText: 'Profile Name',
                    labelStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                      color: Colors.white38,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.07),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: Color(0xFFFECD6D), width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (errorMessage.isNotEmpty)
                  Text(
                    errorMessage,
                    style:
                        const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                const SizedBox(height: 24),

                // Row tombol Back dan Submit
                Row(
                  children: [
                    // Tombol Back
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white60,
                          side: const BorderSide(color: Colors.white24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Back',
                          style: TextStyle(fontFamily: 'serif',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Tombol Submit
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : submitDisplayName,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFECD6D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Submit',
                                style: TextStyle(fontFamily: 'serif',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}