import 'package:final_project/models/character.dart';
import 'package:final_project/models/spell.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';

class SpellDetailScreen extends StatelessWidget {
  const SpellDetailScreen(
      {super.key, required this.spell, required this.character});

  final Spell spell;
  final Character character;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(spell.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: FancyBorder(
            child: ListView(
              shrinkWrap: true,
              children: [
                Text(
                  spell.name,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                const SizedBox(height: 15),
                BoldTitle('Level: ', spell.level.toString()),
                BoldTitle('Range: ', spell.range),
                BoldTitle('Components: ', spell.components),
                BoldTitle('Duration: ', spell.duration),
                BoldTitle('Casting Time: ', spell.castingTime),
                Text(
                  spell.description,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                if (spell.higherLevel != null && spell.higherLevel!.isNotEmpty)
                  BoldTitle('At Higher Levels: ', spell.higherLevel!),
                const SizedBox(height: 15),
                if (spell.higherLevelDice != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(
                              Theme.of(context).colorScheme.primary),
                        ),
                        onPressed: () {
                          spell.roll(context,
                              character: character,
                              castLevelHigher: 0,);
                        },
                        child: Text(
                          "Roll",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ),
                      if (spell.level != 0 &&
                          spell.higherLevelDice?.length != 1) ...[
                        const SizedBox(width: 15),
                        PopupMenuButton(
                          itemBuilder: (context) {
                            return [
                              for (var i = 0;
                                  i < spell.higherLevelDice!.length;
                                  i++)
                                PopupMenuItem(
                                  child: Text('Level ${spell.level + i}'),
                                  onTap: () {
                                    spell.roll(
                                      context,
                                      character: character,
                                      castLevelHigher: i,
                                    );
                                  },
                                )
                            ];
                          },
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor: WidgetStatePropertyAll(
                                  Theme.of(context).colorScheme.primary),
                            ),
                            onPressed: null,
                            child: Text(
                              'Roll at higher level',
                              style: TextStyle(
                                color:
                                    Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BoldTitle extends StatelessWidget {
  const BoldTitle(this.title, this.text, {super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text),
        ],
      ),
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
