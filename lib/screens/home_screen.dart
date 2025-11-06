import 'package:final_project/db_helpers/firebase_helper.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/providers/characters_provider.dart';
import 'package:final_project/screens/add_character_screen.dart';
import 'package:final_project/screens/character_tabs_screen.dart';
import 'package:final_project/screens/login_screen.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:final_project/widgets/main_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  addCharacter() async {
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

  @override
  Widget build(BuildContext context) {
    final characters = ref.watch(charactersProvider);
    late Widget content;

    if (characters.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            'No characters found',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    } else {
      content = Column(
        children: [
          const SizedBox(height: 16),
          Text(
            'Characters',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          for (var character in characters) ...[
            ListTile(
              title: Text(character.name),
              leading: character.imageUrl != null
                  ? CircleAvatar(
                      backgroundImage: NetworkImage(character.imageUrl!),
                    )
                  : const CircleAvatar(
                      backgroundImage: AssetImage('assets/default-pfp.jpg'),
                    ),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                        CharacterTabsScreen(character: character),
                  ),
                );
              },
            ),
            if (character != characters.last) const Divider(),
          ],
        ],
      );
    }

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              ));
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: FancyBorder(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  content,
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: addCharacter,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      foregroundColor:
                          Theme.of(context).colorScheme.onSecondary,
                    ),
                    child: const Text('Add Character'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
