import 'package:final_project/models/character.dart';

class Weapon {
  Weapon(
      {required this.name,
      required this.dice,
      required this.properties,
      required this.damageType});

  final String name;
  final String dice;
  late final Ability ability;
  late final bool proficient;
  final String damageType;
  final List<String> properties;

  String getDamage(Character c) {
    return '$dice + ${c.getAbilityModifier(ability)}';
  }

  factory Weapon.fromJson(Map<String, dynamic> json) {
    var w = Weapon(
      name: json['name'],
      dice: json['damage']['damage_dice'],
      properties: [],
      damageType: json['damage']['damage_type']['name'],
    );

    for (var property in json['properties']) {
      w.properties.add(property['name']);
    }

    if (json['range']['long'] != null) {
      w.properties.insert(
          0, 'Range: ${json['range']['normal']} / ${json['range']['long']}');
    }

    return w;
  }

  factory Weapon.fromMap(Map<String, dynamic> map) {
    var w = Weapon(
      name: map['name'],
      dice: map['dice'],
      damageType: map['damageType'],
      properties: (map['properties'] as List<dynamic>).map<String>((e) => e as String).toList(),
    );
    w.ability = Ability.values[map['ability']];
    w.proficient = map['proficient'];
    return w;
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dice': dice,
      'ability': ability.index,
      'proficient': proficient,
      'damageType': damageType,
      'properties': properties,
    };
  }
}
