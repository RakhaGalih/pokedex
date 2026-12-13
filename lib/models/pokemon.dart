class PokemonListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<PokemonItem> results;

  const PokemonListResponse({
    required this.count,
    required this.next,
    required this.previous,
    required this.results,
  });

  factory PokemonListResponse.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>? ?? [];
    return PokemonListResponse(
      count: json['count'] as int? ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: rawResults
          .map((item) => PokemonItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PokemonItem {
  final String name;
  final String url;

  const PokemonItem({
    required this.name,
    required this.url,
  });

  factory PokemonItem.fromJson(Map<String, dynamic> json) {
    return PokemonItem(
      name: json['name'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  /// Extracts the numeric ID from a PokéAPI URL like
  /// `https://pokeapi.co/api/v2/pokemon/1/`.
  int? get id {
    final segments = Uri.tryParse(url)?.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments == null || segments.isEmpty) return null;
    return int.tryParse(segments.last);
  }

  /// Official artwork URL derived from the Pokémon ID.
  String? get imageUrl {
    final pokemonId = id;
    if (pokemonId == null) return null;
    return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$pokemonId.png';
  }
}

class PokemonSpriteEntry {
  final String label;
  final String url;

  const PokemonSpriteEntry({
    required this.label,
    required this.url,
  });
}

class PokemonDetail {
  final int id;
  final String name;
  final int height; // in decimetres
  final int weight; // in hectograms
  final List<String> types;
  final List<String> abilities;
  final List<PokemonStat> stats;
  final String? spriteUrl;
  final String? shinySpriteUrl;
  final List<PokemonSpriteEntry> spritesGallery;

  const PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.abilities,
    required this.stats,
    required this.spriteUrl,
    required this.shinySpriteUrl,
    required this.spritesGallery,
  });

  double get heightInMeters => height / 10.0;
  double get weightInKg => weight / 10.0;

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final rawTypes = json['types'] as List<dynamic>? ?? [];
    final rawAbilities = json['abilities'] as List<dynamic>? ?? [];
    final rawStats = json['stats'] as List<dynamic>? ?? [];
    final sprites = json['sprites'] as Map<String, dynamic>?;
    final other = sprites?['other'] as Map<String, dynamic>?;
    final artwork = other?['official-artwork'] as Map<String, dynamic>?;
    final home = other?['home'] as Map<String, dynamic>?;

    final gallery = <PokemonSpriteEntry>[];
    void addSprite(String label, dynamic value) {
      if (value is String && value.isNotEmpty) {
        gallery.add(PokemonSpriteEntry(label: label, url: value));
      }
    }

    addSprite('Front', sprites?['front_default']);
    addSprite('Back', sprites?['back_default']);
    addSprite('Shiny', sprites?['front_shiny']);
    addSprite('Back Shiny', sprites?['back_shiny']);
    addSprite('HOME', home?['front_default']);
    addSprite('HOME Shiny', home?['front_shiny']);

    return PokemonDetail(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      height: json['height'] as int? ?? 0,
      weight: json['weight'] as int? ?? 0,
      types: rawTypes
          .map((t) => (t['type']?['name'] as String?) ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),
      abilities: rawAbilities
          .map((a) => (a['ability']?['name'] as String?) ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),
      stats: rawStats
          .map((s) => PokemonStat.fromJson(s as Map<String, dynamic>))
          .toList(),
      spriteUrl: (artwork?['front_default'] as String?) ??
          (sprites?['front_default'] as String?),
      shinySpriteUrl: (artwork?['front_shiny'] as String?) ??
          (sprites?['front_shiny'] as String?),
      spritesGallery: gallery,
    );
  }
}

class PokemonStat {
  final String name;
  final int baseStat;

  const PokemonStat({
    required this.name,
    required this.baseStat,
  });

  factory PokemonStat.fromJson(Map<String, dynamic> json) {
    return PokemonStat(
      name: (json['stat']?['name'] as String?) ?? '',
      baseStat: json['base_stat'] as int? ?? 0,
    );
  }
}
