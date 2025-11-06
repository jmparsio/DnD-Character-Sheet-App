import 'package:final_project/models/item.dart';
import 'package:final_project/models/spell.dart';
import 'package:final_project/models/weapon.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

final uri = Uri.parse('https://www.dnd5eapi.co');


Future<Spell> spellFromPath(String url) async {
  final spellUri = uri.replace(path: url);

  final response = await http.get(spellUri);

  if (response.statusCode == 200) {
    return Spell.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Failed to load spell from $url');
  }
}

Future<Map<String, String>> getAllSpells() async {
  final response = await http.get(uri.replace(path: '/api/spells'));

  if (response.statusCode != 200) {
    throw Exception('Failed to load spells');
  }
  
  Map<String, String> spells = {};

  for (var spell in jsonDecode(response.body)['results']) {
    spells[spell['name']] = spell['url'];
  }
  return spells;
}

Future<Weapon> weaponFromPath(String url) async {
  final weaponUri = uri.replace(path: url);

  final response = await http.get(weaponUri);

  if (response.statusCode == 200) {
    return Weapon.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Failed to load weapon from $url');
  }
}

Future<Map<String, String>> getAllWeapons() async {
  final response = await http.get(uri.replace(path: '/api/equipment-categories/weapon'));

  if (response.statusCode != 200) {
    throw Exception('Failed to load weapons');
  }
  
  Map<String, String> weapons = {};

  for (var weapon in jsonDecode(response.body)['equipment']) {
    if (!(weapon['url'].contains('magic-item') || weapon['name'] == 'Net')){
      weapons[weapon['name']] = weapon['url'];
    }
  }
  return weapons;
}

Future<Item> itemFromPath(String url) async {
  final itemUri = uri.replace(path: url);

  final response = await http.get(itemUri);

  if (response.statusCode == 200) {
    return Item.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Failed to load item from $url');
  }
}

Future<Map<String, String>> getAllItems() async {
  final response = await http.get(uri.replace(path: '/api/equipment'));

  if (response.statusCode != 200) {
    throw Exception('Failed to load items');
  }
  
  Map<String, String> items = {};

  for (var item in jsonDecode(response.body)['results']) {
    items[item['name']] = item['url'];
  }
  return items;
}