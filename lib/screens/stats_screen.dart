import 'dart:math';

import 'package:final_project/db_helpers/firebase_helper.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/screens/dice_screen.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.character});

  final Character character;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  Widget build(BuildContext context) {
    int changeHP = 0;

    return Center(
      child: Column(children: [
        SizedBox(
          width: double.infinity,
          height: 90,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: MenuAnchor(
              builder: (context, controller, child) {
                return InkWell(
                  onTap: () {
                    controller.open();
                  },
                  child: child,
                );
              },
              menuChildren: [
                PopupMenuItem(
                    child: TextField(
                  autofocus: true,
                  onChanged: (value) {
                    if (int.tryParse(value) != null) {
                      changeHP = int.parse(value);
                    }
                  },
                )),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.healing),
                  child: const Text('Heal'),
                  onPressed: () {
                    setState(() {
                      int initialHealth = widget.character.currentHitPoints;
                      widget.character.heal(changeHP);
                      dbUpdateCharacter(widget.character).then((success) {
                        if (!success) {
                          widget.character.currentHitPoints = initialHealth;
                        }
                      });
                    });
                  },
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.local_fire_department),
                  child: const Text('Damage'),
                  onPressed: () {
                    setState(() {
                      int initialHealth = widget.character.currentHitPoints;
                      widget.character.damage(changeHP);
                      dbUpdateCharacter(widget.character).then((success) {
                        if (!success) {
                          widget.character.currentHitPoints = initialHealth;
                        }
                      });
                    });
                  },
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.favorite),
                  child: const Text('Set HP'),
                  onPressed: () {
                    setState(() {
                      int initialHealth = widget.character.currentHitPoints;
                      widget.character.currentHitPoints =
                          min(changeHP, widget.character.maxHitPoints);
                      dbUpdateCharacter(widget.character).then((success) {
                        if (!success) {
                          widget.character.currentHitPoints = initialHealth;
                        }
                      });
                    });
                  },
                ),
              ],
              child: FancyBorder(
                horizontalPadding: 0,
                verticalPadding: 0,
                child: Stack(
                  children: [
                    Container(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                    ),
                    FractionallySizedBox(
                      widthFactor: widget.character.currentHitPoints /
                          widget.character.maxHitPoints,
                      child: Container(
                          color: Theme.of(context).colorScheme.primary),
                    ),
                    Container(
                      height: 75,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 15),
                      child: Text(
                        "${widget.character.currentHitPoints} / ${widget.character.maxHitPoints}",
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              foreground: Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 2
                                ..color = Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                    Container(
                      height: 75,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 15),
                      child: Text(
                        "${widget.character.currentHitPoints} / ${widget.character.maxHitPoints}",
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Column(
                  children: [
                    FancyBorder(
                      horizontalPadding: 0,
                      child: Column(
                        children: [
                          for (var ability in Ability.values)
                            ListTile(
                              title:
                                  Text(capitalizeEnumVal(ability.toString())),
                              subtitle: Text(widget
                                  .character.abilityScores[ability]
                                  .toString()),
                              trailing: Text(
                                  '${widget.character.getAbilityModifier(ability) > 0 ? '+${widget.character.getAbilityModifier(ability)}' : widget.character.getAbilityModifier(ability)}'),
                              tileColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHigh,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 100,
                      width: 100,
                      child: FancyBorder(
                        horizontalPadding: 0,
                        verticalPadding: 0,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'AC',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              widget.character.armorClass.toString(),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: FancyBorder(
                  horizontalPadding: 7,
                  verticalPadding: 5,
                  child: Column(children: [
                    for (var skill in Skills.values)
                      InkWell(
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return DiceScreen(
                                die: 20,
                                num: 1,
                                mod: widget.character.getSkillModifier(skill));
                          }));
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Text(capitalizeEnumVal(skill.toString()),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontSize: 12)),
                              const Spacer(),
                              Text(
                                  '${widget.character.getSkillModifier(skill) > 0 ? '+${widget.character.getSkillModifier(skill)}' : widget.character.getSkillModifier(skill)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                          fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            )
          ],
        ),
      ]),
    );
  }
}
