import 'package:final_project/db_helpers/dnd_helper.dart';
import 'package:final_project/db_helpers/firebase_helper.dart';
import 'package:final_project/providers/characters_provider.dart';
import 'package:final_project/screens/add_item_screen.dart';
import 'package:final_project/screens/add_spell_screen.dart';
import 'package:final_project/screens/add_weapon_screen.dart';
import 'package:final_project/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoadingScreen extends ConsumerWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (spellsList == null) {
      getAllSpells().then((value) {
        spellsList = value;
      });
    }
    if (weaponsList == null) {
      getAllWeapons().then((value) {
        weaponsList = value;
      });
    }
    if (itemsList == null) {
      getAllItems().then((value) {
        itemsList = value;
      });
    }
    dbGetAllCharacters().then((value) {
      ref.read(charactersProvider.notifier).setCharacters(value);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    });
    

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
