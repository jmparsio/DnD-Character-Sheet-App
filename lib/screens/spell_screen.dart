import 'package:final_project/models/character.dart';
import 'package:final_project/models/spell.dart';
import 'package:final_project/screens/spell_detail_screen.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';

class SpellScreen extends StatelessWidget {
  const SpellScreen({super.key, required this.character, required this.removeSpell});

  final Character character;
  final void Function(Spell) removeSpell;

  @override
  Widget build(BuildContext context) {
    if (character.spells.isNotEmpty) {
      Map<int, List<Spell>> spellsByLevel = {};

      for (var spell in character.spells) {
        if (spellsByLevel[spell.level] == null) {
          spellsByLevel[spell.level] = [];
        }
        spellsByLevel[spell.level]!.add(spell);
      }

      return Center(
          child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          shrinkWrap: true,
          children: [
            RichText(
                text: TextSpan(
              children: [
                if (character.spellCastingAbility != null) ...[
                  const TextSpan(
                      text: 'Spellcasting Ability: ',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(
                      text:
                          '${character.spellCastingAbility.toString().split('.').last.substring(0, 3).toUpperCase()}\n',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
                const TextSpan(
                    text: 'Spell Save DC: ',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(
                    text: character.spellSaveDC.toString(),
                    style: Theme.of(context).textTheme.titleMedium),
              ],
              style: Theme.of(context).textTheme.titleMedium,
            )),
            for (var level in spellsByLevel.keys.toList()..sort())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1),
                child: FancyBorder(
                  child: Column(
                    children: [
                      Center(
                        child: Text('Level $level Spells',
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      for (var spell in spellsByLevel[level]!)
                        Dismissible(
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Theme.of(context).colorScheme.error,
                            ),
                            child: const Icon(Icons.delete),
                          ),
                          key: ValueKey(spell),
                          onDismissed: (direction) {
                            removeSpell(spell);
                          },
                          child: ListTile(
                            title: Text(spell.name),
                            trailing: spell.higherLevelDice != null
                                ? IconButton(
                                    icon: const Icon(Icons.auto_fix_high),
                                    onPressed: () {
                                      spell.roll(context,
                                          character: character,
                                          castLevelHigher: 0);
                                    },
                                  )
                                : null,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return SpellDetailScreen(
                                      spell: spell,
                                      character: character,
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ));
    } else {
      return const Center(child: Text('No spells available'));
    }
  }
}
