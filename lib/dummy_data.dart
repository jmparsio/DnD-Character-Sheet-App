import 'dart:math';

import 'package:final_project/db_helpers/dnd_helper.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/models/item.dart';
import 'package:final_project/models/spell.dart';

import 'package:final_project/models/weapon.dart';
import 'package:final_project/screens/add_item_screen.dart';
import 'package:final_project/screens/add_spell_screen.dart';
import 'package:final_project/screens/add_weapon_screen.dart';

Future<List<dynamic>> addAll() async {
  List<String> spellUrlsToAdd = [];
  List<String> weaponUrlsToAdd = [];
  List<String> itemUrlsToAdd = [];
  var random = Random();
  for (int i = 0; i < 20; i++) {
    int randomIndex = random.nextInt(spellsList!.length);
    spellUrlsToAdd.add(spellsList!.values.elementAt(randomIndex));
  }
  for (int i = 0; i < 5; i++) {
    int randomIndex = random.nextInt(weaponsList!.length);
    int randomIndex2 = random.nextInt(itemsList!.length);
    itemUrlsToAdd.add(itemsList!.values.elementAt(randomIndex2));
    weaponUrlsToAdd.add(weaponsList!.values.elementAt(randomIndex));
  }

  List<Spell> spells = [];
  List<Weapon> weapons = [];
  List<Item> items = [];

  for (var url in weaponUrlsToAdd) {
    Weapon w = await weaponFromPath(url);
    w.ability = Ability.strength;
    w.proficient = true;
    weapons.add(w);
  }

  for (var url in spellUrlsToAdd) {
    Spell s = await spellFromPath(url);
    spells.add(s);
  }

  for (var url in itemUrlsToAdd) {
    Item i = await itemFromPath(url);
    items.add(i);
  }

  print('done');
  return [spells, weapons, items];
}

Character dummy_character = Character(
  name: "Gatriel",
  id: "XKJa4trT2GUzu5mE3Z7q",
  proficientSkills: [
    Skills.history,
    Skills.insight,
    Skills.investigation,
    Skills.perception,
    Skills.persuasion,
    Skills.survival
  ],
  expertiseSkills: [Skills.intimidation],
  abilityScores: {
    Ability.strength: 29,
    Ability.dexterity: 15,
    Ability.constitution: 15,
    Ability.intelligence: 12,
    Ability.wisdom: 8,
    Ability.charisma: 13,
  },
  maxHitPoints: 163,
  currentHitPoints: 100,
  armorClass: 21,
  level: 15,
  jackOfAllTrades: false,
);

Character dummy_character2 = Character(
  id: '2',
  name: 'Aria Windrunner',
  proficientSkills: [
    Skills.acrobatics,
    Skills.survival,
    Skills.perception,
    Skills.stealth,
  ],
  expertiseSkills: [Skills.survival],
  abilityScores: {
    Ability.strength: 14,
    Ability.dexterity: 20,
    Ability.constitution: 14,
    Ability.intelligence: 12,
    Ability.wisdom: 16,
    Ability.charisma: 10,
  },
  maxHitPoints: 120,
  currentHitPoints: 120,
  armorClass: 18,
  level: 12,
  jackOfAllTrades: false,
  spellCastingAbility: Ability.wisdom,
);
