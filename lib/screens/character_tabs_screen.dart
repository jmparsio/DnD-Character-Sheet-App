import 'package:final_project/db_helpers/firebase_helper.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/models/item.dart';
import 'package:final_project/models/spell.dart';
import 'package:final_project/models/weapon.dart';
import 'package:final_project/screens/add_item_screen.dart';
import 'package:final_project/screens/add_spell_screen.dart';
import 'package:final_project/screens/add_weapon_screen.dart';
import 'package:final_project/screens/item_screen.dart';
import 'package:final_project/screens/spell_screen.dart';
import 'package:final_project/screens/stats_screen.dart';
import 'package:final_project/screens/weapons_screen.dart';
import 'package:final_project/widgets/main_drawer.dart';
import 'package:flutter/material.dart';

class CharacterTabsScreen extends StatefulWidget {
  const CharacterTabsScreen({super.key, required this.character});

  final Character character;

  @override
  State<CharacterTabsScreen> createState() {
    return _CharacterTabsScreenState();
  }
}

class _CharacterTabsScreenState extends State<CharacterTabsScreen> {
  int _selectedIndex = 0;
  String _title = 'Stats';
  IconButton? _action;

  void addSpell() async {
    Spell s =
        await Navigator.push(context, MaterialPageRoute(builder: (context) {
      return const AddSpellScreen();
    }));
    widget.character.spells.add(s);

    dbUpdateCharacter(widget.character).then((success) {
      if (success) {
        setState(() {});
      } else {
        widget.character.spells.remove(s);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn\'t add spell'),
          ),
        );
      }
    });
  }

  void removeSpell(Spell s) {
    widget.character.spells.remove(s);

    dbUpdateCharacter(widget.character).then((success) {
      if (success) {
        setState(() {});
      } else {
        widget.character.spells.add(s);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn\'t remove spell'),
          ),
        );
      }
    });
  }

  void addWeapon() async {
    Weapon w =
        await Navigator.push(context, MaterialPageRoute(builder: (context) {
      return const AddWeaponScreen();
    }));
    setState(() {
      widget.character.weapons.add(w);
    });
  }

  void removeWeapon(Weapon w) {
    widget.character.weapons.remove(w);

    dbUpdateCharacter(widget.character).then((success) {
      if (success) {
        setState(() {});
      } else {
        widget.character.weapons.add(w);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn\'t remove weapon'),
          ),
        );
      }
    });
  }

  void addItem() async {
    Item i =
        await Navigator.push(context, MaterialPageRoute(builder: (context) {
      return const AddItemScreen();
    }));
    setState(() {
      widget.character.items.add(i);
    });
  }

  void removeItem(Item i) {
    widget.character.items.remove(i);

    dbUpdateCharacter(widget.character).then((success) {
      if (success) {
        setState(() {});
      } else {
        widget.character.items.add(i);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn\'t remove item'),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    late Widget content;

    switch (_selectedIndex) {
      case 0:
        content = StatsScreen(character: widget.character);
        _title = 'Stats';
        _action = null;
      case 1:
        content = SpellScreen(
          character: widget.character,
          removeSpell: removeSpell,
        );
        _title = 'Spells';
        _action = IconButton(
          icon: const Icon(Icons.add),
          onPressed: addSpell,
        );
      case 2:
        content = WeaponsScreen(character: widget.character);
        _title = 'Weapons';
        _action = IconButton(
          icon: const Icon(Icons.add),
          onPressed: addWeapon,
        );
      case 3:
        content = ItemScreen(character: widget.character);
        _title = 'Inventory';
        _action = IconButton(
          icon: const Icon(Icons.add),
          onPressed: addItem,
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(text: widget.character.name, style: Theme.of(context).textTheme.titleLarge),
              TextSpan(
                text: '\n$_title',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ]
          ),
        ),
        actions: [
          if (_action != null) _action!,
          CircleAvatar(
            radius: 20,
            backgroundImage: widget.character.imageUrl != null ? NetworkImage(widget.character.imageUrl!) : const AssetImage('assets/default-pfp.jpg'),
          ),
          const SizedBox(width: 5),
        ],
      ),
      resizeToAvoidBottomInset: false,
      drawer: MainDrawer(character: widget.character),
      body: content,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurface,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.view_list),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Spells',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.security),
            label: 'Weapons',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.backpack),
            label: 'Inventory',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
