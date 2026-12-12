import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class HttpService {
  static String get baseUrl {
    final envUrl = dotenv.env['POKEAPI_BASE_URL'];
    if (envUrl == null || envUrl.trim().isEmpty) {
      throw StateError('POKEAPI_BASE_URL is not set in .env');
    }
    return envUrl.trim();
  }

  final http.Client _client;

  HttpService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches a paginated list of Pokémon from [url] (defaults to [baseUrl]).
  Future<PokemonListResponse> fetchPokemonList({String? url}) async {
    final uri = Uri.parse(url ?? baseUrl);
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PokemonListResponse.fromJson(json);
    }

    throw Exception(
      'Failed to load Pokémon list (status: ${response.statusCode})',
    );
  }

  /// Fetches detailed information for a single Pokémon from its detail [url].
  Future<PokemonDetail> fetchPokemonDetail(String url) async {
    final uri = Uri.parse(url);
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return PokemonDetail.fromJson(json);
    }

    throw Exception(
      'Failed to load Pokémon detail (status: ${response.statusCode})',
    );
  }
}
