import 'package:final_project/models/character.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CharactersNotifier extends StateNotifier<List<Character>> {
  CharactersNotifier() : super([]);

  void addCharacter(Character character) {
    state = [...state, character];
  }

  void removeCharacter(Character character) {
    state = state.where((c) => c != character).toList();
  }

  void clear() {
    state = [];
  }

  void setCharacters(List<Character> characters) {
    state = characters;
  }

  void updateCharacter(Character character) {
    state = [
      for (final c in state)
        if (c.id == character.id) character else c
    ];
  }
}

final charactersProvider =
    StateNotifierProvider<CharactersNotifier, List<Character>>(
  (ref) => CharactersNotifier(),
);
