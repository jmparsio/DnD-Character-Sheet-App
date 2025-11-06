import 'package:final_project/models/item.dart';
import 'package:final_project/models/spell.dart';
import 'package:final_project/models/weapon.dart';

enum Ability {
  strength,
  dexterity,
  constitution,
  intelligence,
  wisdom,
  charisma,
}

enum Skills {
  acrobatics,
  animalHandling,
  arcana,
  athletics,
  deception,
  history,
  insight,
  intimidation,
  investigation,
  medicine,
  nature,
  perception,
  performance,
  persuasion,
  religion,
  sleightOfHand,
  stealth,
  survival,
}

const Map<Skills, Ability> skillToAbility = {
  Skills.acrobatics: Ability.dexterity,
  Skills.animalHandling: Ability.wisdom,
  Skills.arcana: Ability.intelligence,
  Skills.athletics: Ability.strength,
  Skills.deception: Ability.charisma,
  Skills.history: Ability.intelligence,
  Skills.insight: Ability.wisdom,
  Skills.intimidation: Ability.charisma,
  Skills.investigation: Ability.intelligence,
  Skills.medicine: Ability.wisdom,
  Skills.nature: Ability.intelligence,
  Skills.perception: Ability.wisdom,
  Skills.performance: Ability.charisma,
  Skills.persuasion: Ability.charisma,
  Skills.religion: Ability.intelligence,
  Skills.sleightOfHand: Ability.dexterity,
  Skills.stealth: Ability.dexterity,
  Skills.survival: Ability.wisdom,
};

class Character {
  Character({
    required this.name,
    required this.id,
    required this.proficientSkills,
    required this.expertiseSkills,
    required this.abilityScores,
    required this.maxHitPoints,
    required this.currentHitPoints,
    required this.armorClass,
    required this.level,
    this.jackOfAllTrades = false,
    this.spellCastingAbility,
  });

  String name;
  String id;
  List<Skills> proficientSkills;
  List<Skills> expertiseSkills;
  Map<Ability, int> abilityScores;
  int maxHitPoints;
  int currentHitPoints;
  int armorClass;
  int level;
  bool jackOfAllTrades;
  Ability? spellCastingAbility;
  List<Weapon> weapons = [];
  List<Spell> spells = [];
  List<Item> items = [];
  String? imageUrl;

  int getAbilityModifier(Ability ability) {
    return (abilityScores[ability]! - 10) ~/ 2;
  }

  int getSkillModifier(Skills skill) {
    int modifier = getAbilityModifier(skillToAbility[skill]!) +
        (proficientSkills.contains(skill) ? proficiencyBonus : 0) +
        (expertiseSkills.contains(skill) ? proficiencyBonus : 0);
    if (jackOfAllTrades && !proficientSkills.contains(skill)) {
      modifier += proficiencyBonus ~/ 2;
    }
    return modifier;
  }

  int get proficiencyBonus {
    return (level + 7) ~/ 4;
  }

  void heal(int amount) {
    currentHitPoints += amount;
    if (currentHitPoints > maxHitPoints) {
      currentHitPoints = maxHitPoints;
    }
  }

  void damage(int amount) {
    currentHitPoints -= amount;
    if (currentHitPoints < 0) {
      currentHitPoints = 0;
    }
  }

  int get spellAttack {
    if (spellCastingAbility == null) {
      return 0;
    }
    return getAbilityModifier(spellCastingAbility!);
  }

  int get spellSaveDC {
    return 8 + proficiencyBonus + spellAttack;
  }

  Map<String, dynamic> toMap() {
    var list = [0, 0, 0, 0, 0, 0];

    for (var ability in Ability.values) {
      list[ability.index] = abilityScores[ability]!;
    }

    return {
      'name': name,
      'proficientSkills': proficientSkills.map((e) => e.index).toList(),
      'expertiseSkills': expertiseSkills.map((e) => e.index).toList(),
      'abilityScores': list,
      'maxHitPoints': maxHitPoints,
      'currentHitPoints': currentHitPoints,
      'armorClass': armorClass,
      'level': level,
      'jackOfAllTrades': jackOfAllTrades,
      'spellCastingAbility': spellCastingAbility?.index,
      'weapons': weapons.map((e) => e.toMap()).toList(),
      'spells': spells.map((e) => e.toMap()).toList(),
      'items': items.map((e) => e.toMap()).toList(),
      'imageUrl': imageUrl,
    };
  }

  factory Character.fromMap(Map<String, dynamic> map, String id) {
    Map<Ability, int> scores = {};
    for (var i = 0; i < 6; i++) {
      scores[Ability.values[i]] = map['abilityScores'][i];
    }

    Character c = Character(
      name: map['name'],
      id: id,
      proficientSkills: (map['proficientSkills'] as List)
          .map((e) => Skills.values[e])
          .toList(),
      expertiseSkills: (map['expertiseSkills'] as List)
          .map((e) => Skills.values[e])
          .toList(),
      abilityScores: scores,
      maxHitPoints: map['maxHitPoints'],
      currentHitPoints: map['currentHitPoints'],
      armorClass: map['armorClass'],
      level: map['level'],
      jackOfAllTrades: map['jackOfAllTrades'],
      spellCastingAbility: map['spellCastingAbility'] != null ? Ability.values[map['spellCastingAbility']] : null,
    );
    c.imageUrl = map['imageUrl'];
    c.weapons = (map['weapons'] as List).map((e) => Weapon.fromMap(e)).toList();
    c.spells = (map['spells'] as List).map((e) => Spell.fromMap(e)).toList();
    c.items = (map['items'] as List).map((e) => Item.fromMap(e)).toList();
    return c;
  }
}

String capitalizeEnumVal(String s) {
  if (s == 'animalHandling') {
    return 'Animal Handling';
  } else if (s == 'sleightOfHand') {
    return 'Sleight of Hand';
  }
  s = s.split('.').last;
  return s[0].toUpperCase() + s.substring(1);
}
