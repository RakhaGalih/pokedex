class PokemonFormatter {
  PokemonFormatter._();

  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static String formatAbility(String ability) {
    return capitalize(ability.replaceAll('-', ' '));
  }

  static String formatId(int? id) {
    if (id == null) return '';
    return '#${id.toString().padLeft(3, '0')}';
  }

  static String formatStatLabel(String statName) {
    switch (statName.toLowerCase()) {
      case 'hp':
        return 'HP';
      case 'attack':
        return 'ATK';
      case 'defense':
        return 'DEF';
      case 'special-attack':
        return 'SP.ATK';
      case 'special-defense':
        return 'SP.DEF';
      case 'speed':
        return 'SPD';
      default:
        return capitalize(statName);
    }
  }
}
