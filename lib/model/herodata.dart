// Model data untuk response SuperHero API
// Struktur JSON: { response, results-for, results: [...] }

class HeroData {
  final String response;
  final String resultsFor;
  final List<Result> results;

  HeroData({
    required this.response,
    required this.resultsFor,
    required this.results,
  });

  factory HeroData.fromJson(Map<String, dynamic> json) => HeroData(
        response: json["response"] ?? '',
        resultsFor: json["results-for"] ?? '',
        results: json["results"] == null
            ? []
            : List<Result>.from(
                (json["results"] as List).map((x) => Result.fromJson(x))),
      );
}

class Result {
  final String? id;
  final String? name;
  final Powerstats? powerstats;
  final Biography? biography;
  final Appearance? appearance;
  final String? img;

  Result({
    required this.id,
    required this.name,
    required this.powerstats,
    required this.biography,
    required this.appearance,
    required this.img,
  });

  factory Result.fromJson(Map<String, dynamic> json) {
    // Ambil URL gambar dan pastikan pakai HTTPS
    String? imageUrl;
    if (json["image"] != null && json["image"]["url"] != null) {
      imageUrl = json["image"]["url"].toString();
      // Paksa HTTPS - ganti http:// menjadi https://
      if (imageUrl.startsWith('http://')) {
        imageUrl = 'https://' + imageUrl.substring(7);
      }
      // Trim whitespace atau karakter aneh
      imageUrl = imageUrl.trim();
      // Jika URL kosong setelah trim, set null
      if (imageUrl.isEmpty) imageUrl = null;
    }

    return Result(
      id: json["id"],
      name: json["name"],
      powerstats: json["powerstats"] == null
          ? null
          : Powerstats.fromJson(json["powerstats"]),
      biography: json["biography"] == null
          ? null
          : Biography.fromJson(json["biography"]),
      appearance: json["appearance"] == null
          ? null
          : Appearance.fromJson(json["appearance"]),
      img: imageUrl,
    );
  }
}

class Powerstats {
  final String? intelligence;
  final String? strength;
  final String? speed;
  final String? durability;
  final String? power;
  final String? combat;

  Powerstats({
    this.intelligence,
    this.strength,
    this.speed,
    this.durability,
    this.power,
    this.combat,
  });

  factory Powerstats.fromJson(Map<String, dynamic> json) => Powerstats(
        intelligence: json["intelligence"],
        strength: json["strength"],
        speed: json["speed"],
        durability: json["durability"],
        power: json["power"],
        combat: json["combat"],
      );
}

class Biography {
  final String? fullName;
  final String? publisher;
  final String? alignment;

  Biography({
    this.fullName,
    this.publisher,
    this.alignment,
  });

  factory Biography.fromJson(Map<String, dynamic> json) => Biography(
        fullName: json["full-name"],
        publisher: json["publisher"],
        alignment: json["alignment"],
      );
}

class Appearance {
  final String? gender;
  final String? race;

  Appearance({
    this.gender,
    this.race,
  });

  factory Appearance.fromJson(Map<String, dynamic> json) => Appearance(
        gender: json["gender"],
        race: json["race"],
      );
}