import 'package:final_project/db_helpers/firebase_helper.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/providers/characters_provider.dart';
import 'package:final_project/screens/add_character_screen.dart';
import 'package:final_project/screens/character_tabs_screen.dart';
import 'package:final_project/screens/dice_screen.dart';
import 'package:final_project/screens/home_screen.dart';
import 'package:final_project/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainDrawer extends ConsumerWidget {
  const MainDrawer({super.key, this.character});

  final Character? character;

  void addCharacter(BuildContext context, WidgetRef ref) async {
    Character? c =
        await Navigator.of(context).push<Character>(MaterialPageRoute(
      builder: (context) {
        return const AddCharacterScreen();
      },
    ));
    if (c == null) {
      return;
    }
    dbAddCharacter(c).then(
      (value) {
        if (value == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Couldn\'t add character'),
            ),
          );
        } else {
          c.id = value;
          ref.read(charactersProvider.notifier).addCharacter(c);
        }
      },
    );
  }

  void updateCharacter(BuildContext context, WidgetRef ref) async {
    Ability? initialSpellcastingAbility = character!.spellCastingAbility;
    List<Skills> initialProficientSkills = character!.proficientSkills;
    List<Skills> initialExpertiseSkills = character!.expertiseSkills;
    bool initialJack = character!.jackOfAllTrades;
    String? initialUrl = character!.imageUrl;
    Character? c = await Navigator.of(context).push<Character>(
        MaterialPageRoute(
            builder: (context) => AddCharacterScreen(character: character!)));

    if (c == null) {
      character!.spellCastingAbility = initialSpellcastingAbility;
      character!.proficientSkills = initialProficientSkills;
      character!.expertiseSkills = initialExpertiseSkills;
      character!.jackOfAllTrades = initialJack;
      character!.imageUrl = initialUrl;
      return;
    }
    dbUpdateCharacter(character!).then(
      (success) {
        if (success) {
          ref.read(charactersProvider.notifier).updateCharacter(c);
          Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (context) => CharacterTabsScreen(character: c),
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Couldn\'t update character'),
            ),
          );
        }
      },
    );
  }

  void deleteCharacter(BuildContext context, WidgetRef ref) {
    dbDeleteCharacter(character!).then(
      (success) {
        if (success) {
          ref.read(charactersProvider.notifier).removeCharacter(character!);
          Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Couldn\'t delete character'),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var characters = ref.watch(charactersProvider);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Column(
              children: [
                Text(
                  character == null
                      ? 'D&D Character Sheets'
                      : '${character!.name} Character Sheet',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  FirebaseAuth.instance.currentUser!.email!,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ));
            },
          ),
          ListTile(
            leading: const Icon(Icons.casino),
            title: const Text('Roll Dice'),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const DiceScreen(die: 20, num: 1, mod: 0),
              ));
            },
          ),
          if (character != null) ...[
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Edit Character'),
              onTap: () {
                updateCharacter(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete Character'),
              onTap: () {
                deleteCharacter(context, ref);
              },
            ),
          ],
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              FirebaseAuth.instance.signOut();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: Text(
                'Characters',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          for (var character in characters)
            ListTile(
              leading: CircleAvatar(
                backgroundImage: character.imageUrl != null
                    ? NetworkImage(character.imageUrl!)
                    : const AssetImage('assets/default-pfp.jpg'),
              ),
              title: Text(character.name),
              onTap: () {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (context) =>
                        CharacterTabsScreen(character: character)));
              },
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add Character'),
            onTap: () {
              addCharacter(context, ref);
            },
          ),
        ],
      ),
    );
  }
}
