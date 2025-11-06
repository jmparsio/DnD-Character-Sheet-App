import 'package:final_project/models/character.dart';
import 'package:final_project/screens/dice_screen.dart';
import 'package:flutter/material.dart';

class Spell {
  const Spell({
    required this.name,
    required this.description,
    required this.level,
    required this.components,
    required this.range,
    required this.duration,
    required this.castingTime,
    this.higherLevel,
    this.higherLevelDice,
    required this.attackRoll,
  });

  final String name;
  final String description;
  final int level;
  final String components;
  final String range;
  final String duration;
  final String castingTime;
  final String? higherLevel;
  final List<String>? higherLevelDice;
  final bool attackRoll;

  factory Spell.fromJson(Map<String, dynamic> json) {
    return Spell(
      name: json['name'],
      description: json['desc'].join('\n'),
      level: json['level'],
      higherLevel: json['higher_level']?.join('\n'),
      components: json['components'].join(', ') +
          (json['material'] != null ? ' (${json['material']})' : ''),
      range: json['range'],
      duration: json['duration'],
      castingTime: json['casting_time'],
      higherLevelDice: json['damage'] != null
          ? json['damage'][json['level'] != 0
                  ? 'damage_at_slot_level'
                  : 'damage_at_character_level']
              .values
              .map<String>((e) {
              return e.toString();
            }).toList()
          : null,
      attackRoll: json['attack_type'] != null,
    );
  }

  factory Spell.fromMap(Map<String, dynamic> map) {
    return Spell(
      name: map['name'],
      description: map['description'],
      level: map['level'],
      components: map['components'],
      range: map['range'],
      duration: map['duration'],
      castingTime: map['castingTime'],
      higherLevel: map['higherLevel'],
      higherLevelDice:
          map['higherLevelDice']?.map<String>((e) => e as String).toList(),
      attackRoll: map['attackRoll'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'level': level,
      'components': components,
      'range': range,
      'duration': duration,
      'castingTime': castingTime,
      'higherLevel': higherLevel,
      'higherLevelDice': higherLevelDice,
      'attackRoll': attackRoll,
    };
  }

  void roll(
    context, {
    required Character character,
    required int castLevelHigher,
  }) {
    if (higherLevelDice == null) {
      return;
    }

    int modifier = character.spellAttack;
    Widget? w;
    String damage;
    if (level == 0) {
      if (character.level >= 17) {
        damage = higherLevelDice![3];
      } else if (character.level >= 11) {
        damage = higherLevelDice![2];
      } else if (character.level >= 5) {
        damage = higherLevelDice![1];
      } else {
        damage = higherLevelDice![0];
      }
    } else {
      damage = higherLevelDice![castLevelHigher];
    }
    damage = damage.toLowerCase().replaceAll('mod', modifier.toString());
    
    if (attackRoll) {
      w = DiceScreen(
        die: 20,
        mod: modifier,
        num: 1,
        damage: damage,
      );
    } else {
      w = DiceScreen.fromStr(damage);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return w!;
        },
      ),
    );
  }
}
