import 'package:final_project/models/character.dart';
import 'package:final_project/models/weapon.dart';
import 'package:final_project/screens/dice_screen.dart';
import 'package:flutter/material.dart';

import '../widgets/fancy_border.dart';

class WeaponsScreen extends StatelessWidget {
  const WeaponsScreen({super.key, required this.character});

  final Character character;

  String toHit(Weapon w) {
    var modifier = character.getAbilityModifier(w.ability);
    if (w.proficient) {
      modifier += character.proficiencyBonus;
    }
    return modifier > 0 ? '+$modifier' : modifier.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (character.weapons.isNotEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(8),
        child: FancyBorder(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Row(
                children: [
                  SizedBox(width: 4),
                  SizedBox(width: 108, child: Text('Weapon')),
                  SizedBox(width: 58, child: Text('To Hit')),
                  SizedBox(width: 83, child: Text('Damage')),
                  Expanded(child: Text('Properties')),
                ],
              ),
              for (var weapon in character.weapons)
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
                  key: ValueKey(weapon),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHigh,
                            ),
                            width: 100,
                            child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(weapon.name))),
                        InkWell(
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) {
                              return DiceScreen.fromStr('1d20 ${toHit(weapon)}',
                                  damage: weapon.getDamage(character));
                            }));
                          },
                          child: Container(
                              padding: const EdgeInsets.all(4),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHigh,
                              ),
                              width: 50,
                              child: Text(toHit(weapon))),
                        ),
                        Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHigh,
                            ),
                            width: 75,
                            child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(
                                    '${weapon.getDamage(character)} ${weapon.damageType}'))),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHigh,
                            ),
                            child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(weapon.properties.join(', '))),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ));
    } else {
      return const Center(child: Text('No weapons available'));
    }
  }
}
