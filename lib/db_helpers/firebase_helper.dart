import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:final_project/models/character.dart';

Future<List<Character>> dbGetAllCharacters() async {
  var characterCollection = await FirebaseFirestore.instance
      .collection('user_characters')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('characters')
      .get();

  var characters = <Character>[];

  for (var doc in characterCollection.docs) {
    print('----------');
    print(doc.data());
    print('----------');
    characters.add(Character.fromMap(doc.data(), doc.id));
  }

  return characters;
}

Future<String?> dbAddCharacter(Character character) async {
  try {
    var doc = await FirebaseFirestore.instance
        .collection('user_characters')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('characters')
        .add(character.toMap());
    return doc.id;
  } catch (e) {
    print(e);
    return null;
  }
}

Future<bool> dbUpdateCharacter(Character character) async {
  try {
    await FirebaseFirestore.instance
        .collection('user_characters')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('characters')
        .doc(character.id)
        .update(character.toMap());
    return true;
  } catch (e) {
    print(e);
    return false;
  }
}

Future<bool> dbDeleteCharacter(Character character) async {
  try {
    await FirebaseFirestore.instance
        .collection('user_characters')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('characters')
        .doc(character.id)
        .delete();
    return true;
  } catch (e) {
    print(e);
    return false;
  }
}
