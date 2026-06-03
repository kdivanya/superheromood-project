import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/herodata.dart';

class HeroApiConnection {
  static const String _accessToken = '95c8189132c477844b1b2327d9498ea5';

  final String heroName;

  HeroApiConnection({required this.heroName});

  Future<HeroData> getData() async {
    final url = Uri.parse(
      'https://superheroapi.com/api.php/$_accessToken/search/$heroName',
    );

    print('Memanggil API: $url');

    final http.Response response = await http.get(url);

    print('Status code: ${response.statusCode}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      if (jsonData['response'] == 'success') {
        if (jsonData['results'] != null && jsonData['results'].isNotEmpty) {
          final imageUrl = jsonData['results'][0]['image']['url'];
          print('URL gambar pertama: $imageUrl');

          // ===== TAMBAHAN: Test akses URL gambar =====
          await testImageUrl(imageUrl);
          // ==========================================
        }
        return HeroData.fromJson(jsonData);
      } else {
        throw Exception('Hero tidak ditemukan: ${jsonData['error']}');
      }
    } else {
      throw Exception('HTTP Error: ${response.statusCode}');
    }
  }

  // Fungsi untuk test apakah URL gambar bisa diakses
  Future<void> testImageUrl(String imageUrl) async {
    print('========================================');
    print('TEST AKSES GAMBAR:');
    print('URL: $imageUrl');

    try {
      final response = await http.get(Uri.parse(imageUrl));
      print('STATUS CODE: ${response.statusCode}');
      print('UKURAN RESPONSE: ${response.bodyBytes.length} bytes');

      if (response.statusCode == 200) {
        print('HASIL: ✅ GAMBAR BISA DIAKSES');
      } else {
        print('HASIL: ❌ GAMBAR DIBLOKIR (${response.statusCode})');
      }
    } catch (e) {
      print('HASIL: ❌ ERROR - $e');
    }

    print('========================================');
  }
}