import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pokemon_app/models/pokemon.dart';
import 'package:pokemon_app/screens/pokemon_list_screen.dart';
import 'package:pokemon_app/service/http_service.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await dotenv.load(fileName: '.env');
  });
  test('PokemonItem parses ID and imageUrl from PokéAPI URL', () {
    const item = PokemonItem(
      name: 'bulbasaur',
      url: 'https://pokeapi.co/api/v2/pokemon/1/',
    );

    expect(item.id, 1);
    expect(
      item.imageUrl,
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/1.png',
    );
  });

  testWidgets('PokemonListScreen displays Name and Detail URL format',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'count': 2,
          'next': null,
          'previous': null,
          'results': [
            {
              'name': 'bulbasaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/1/',
            },
            {
              'name': 'ivysaur',
              'url': 'https://pokeapi.co/api/v2/pokemon/2/',
            },
          ],
        }),
        200,
      );
    });

    final service = HttpService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: PokemonListScreen(httpService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Name: Bulbasaur'), findsOneWidget);
    expect(
      find.text('Detail URL: https://pokeapi.co/api/v2/pokemon/1/'),
      findsOneWidget,
    );
    expect(find.text('Name: Ivysaur'), findsOneWidget);
    expect(
      find.text('Detail URL: https://pokeapi.co/api/v2/pokemon/2/'),
      findsOneWidget,
    );
  });
}
