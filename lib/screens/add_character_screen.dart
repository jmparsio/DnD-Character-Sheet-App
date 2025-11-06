import 'dart:io';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class AddCharacterScreen extends StatefulWidget {
  const AddCharacterScreen({super.key, this.character});

  final Character? character;

  @override
  State<AddCharacterScreen> createState() {
    return _AddCharacterScreenState();
  }
}

class _AddCharacterScreenState extends State<AddCharacterScreen> {
  late Character character;
  int selectedIndex = 0;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    if (widget.character == null) {
      character = Character(
        name: '',
        id: '',
        proficientSkills: [],
        expertiseSkills: [],
        level: 1,
        jackOfAllTrades: false,
        maxHitPoints: 1,
        currentHitPoints: 1,
        armorClass: 0,
        abilityScores: {
          Ability.strength: 10,
          Ability.dexterity: 10,
          Ability.constitution: 10,
          Ability.intelligence: 10,
          Ability.wisdom: 10,
          Ability.charisma: 10,
        },
      );
    } else {
      character = widget.character!;
    }
    super.initState();
  }

  void pickandUploadImage() async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) {
      return;
    }
    final croppedImage = await ImageCropper().cropImage(sourcePath: image.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          cropStyle: CropStyle.circle,
        ),
        IOSUiSettings(
          title: 'Crop Image',
          cropStyle: CropStyle.circle,
        ),
      ],
    );
    if (croppedImage == null) {
      return;
    }

    try {
      final imageRef = FirebaseStorage.instance.ref().child(
          'users/${FirebaseAuth.instance.currentUser!.uid}/characters/${character.id}.jpg');
      await imageRef.putFile(File(croppedImage.path));
      final imgUrl = await imageRef.getDownloadURL();

      setState(() {
        character.imageUrl = imgUrl;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Couldn\'t upload image'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    late Widget content;

    content = Padding(
      padding: const EdgeInsets.all(10),
      child: Center(
          child: SingleChildScrollView(
              child: FancyBorder(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Center(
                child: Text(
                  'Character',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Name'),
                      initialValue: character.name,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a name';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        character.name = newValue!;
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            decoration:
                                const InputDecoration(labelText: 'Max HP'),
                            initialValue: widget.character == null
                                ? ''
                                : character.maxHitPoints.toString(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a max HP';
                              } else if (int.tryParse(value) == null ||
                                  int.parse(value) < 1) {
                                return 'Please enter a valid max HP';
                              }
                              return null;
                            },
                            onSaved: (newValue) {
                              int hp = int.parse(newValue!);
                              character.maxHitPoints = hp;
                              character.currentHitPoints = hp;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            decoration:
                                const InputDecoration(labelText: 'Armor Class'),
                            initialValue: widget.character == null
                                ? ''
                                : character.armorClass.toString(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter an armor class';
                              } else if (int.tryParse(value) == null ||
                                  int.parse(value) < 0) {
                                return 'Please enter a valid armor class';
                              }
                              return null;
                            },
                            onSaved: (newValue) {
                              character.armorClass = int.parse(newValue!);
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            decoration:
                                const InputDecoration(labelText: 'Level'),
                            initialValue: widget.character == null
                                ? ''
                                : character.level.toString(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a level';
                              } else if (int.tryParse(value) == null ||
                                  int.parse(value) < 1 ||
                                  int.parse(value) > 20) {
                                return 'Please enter a valid level';
                              }
                              return null;
                            },
                            onSaved: (newValue) {
                              character.level = int.parse(newValue!);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Center(
                            child: ElevatedButton(
                              onPressed: pickandUploadImage,
                              style: ButtonStyle(
                                backgroundColor: WidgetStatePropertyAll(
                                  Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                ),
                                foregroundColor: WidgetStatePropertyAll(
                                  Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                              child: const Text(
                                'Edit Character Image',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    GridView.count(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      children: [
                        for (var ability in Ability.values)
                          FancyBorder(
                            horizontalPadding: 10,
                            backroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHigh,
                            child: Center(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  floatingLabelAlignment:
                                      FloatingLabelAlignment.center,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  labelStyle: Theme.of(context)
                                      .textTheme
                                      .titleLarge!
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  labelText:
                                      capitalizeEnumVal(ability.toString())
                                          .substring(0, 3),
                                ),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge,
                                initialValue:
                                    character.abilityScores[ability].toString(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter a value';
                                  } else if (int.tryParse(value) == null ||
                                      int.parse(value) < 1 ||
                                      int.parse(value) > 30) {
                                    return 'Please enter a valid value';
                                  }
                                  return null;
                                },
                                onSaved: (newValue) {
                                  character.abilityScores[ability] =
                                      int.parse(newValue!);
                                },
                              ),
                            ),
                          ),
                      ],
                    )
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownMenu<Ability?>(
                    width: 150,
                    inputDecorationTheme: InputDecorationTheme(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    label: const Text('Spell Casting Ability'),
                    initialSelection: character.spellCastingAbility,
                    dropdownMenuEntries: [
                      const DropdownMenuEntry(value: null, label: "None"),
                      for (var ability in Ability.values)
                        DropdownMenuEntry(
                          value: ability,
                          label: capitalizeEnumVal(ability.toString()),
                        )
                    ],
                    onSelected: (value) {
                      setState(() {
                        character.spellCastingAbility = value;
                      });
                    },
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Jack of All Trades:',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Checkbox(
                    value: character.jackOfAllTrades,
                    onChanged: (value) {
                      setState(() {
                        character.jackOfAllTrades = value!;
                      });
                    },
                  ),
                ],
              ),
              // Ability Scores
              DropdownSearch<Skills>.multiSelection(
                selectedItems: character.proficientSkills,
                dropdownBuilder: (context, selectedItems) {
                  return SizedBox(
                    height: 35,
                    child: ListView(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (var item in selectedItems)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Chip(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                              onDeleted: () {
                                setState(() {
                                  selectedItems.remove(item);
                                });
                              },
                              deleteIcon: const Icon(Icons.close),
                              label: Text(
                                capitalizeEnumVal(item.toString()),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall!
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainer,
                            ),
                          ),
                      ],
                    ),
                  );
                },
                popupProps: PopupPropsMultiSelection.dialog(
                  onItemRemoved: (selectedItems, removedItem) {
                    setState(() {
                      if (character.expertiseSkills.contains(removedItem)) {
                        character.expertiseSkills.remove(removedItem);
                      }
                    });
                  },
                  dialogProps: DialogProps(
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHigh,
                  ),
                  showSearchBox: true,
                  searchFieldProps: const TextFieldProps(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Search Skills',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  title: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                        child: Text(
                      'Proficient Skills',
                      style: Theme.of(context).textTheme.titleLarge,
                    )),
                  ),
                ),
                compareFn: (item1, item2) {
                  return item1 == item2;
                },
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: 'Proficient Skills',
                  ),
                ),
                itemAsString: (item) {
                  return capitalizeEnumVal(item.toString());
                },
                items: (filter, loadProps) {
                  return Skills.values;
                },
                onChanged: (skills) {
                  character.proficientSkills = skills;
                },
              ),
              const SizedBox(height: 10),
              DropdownSearch<Skills>.multiSelection(
                selectedItems: character.expertiseSkills,
                dropdownBuilder: (context, selectedItems) {
                  return SizedBox(
                    height: 35,
                    child: ListView(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (var item in selectedItems)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Chip(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                              onDeleted: () {
                                setState(() {
                                  selectedItems.remove(item);
                                });
                              },
                              deleteIcon: const Icon(Icons.close),
                              label: Text(
                                capitalizeEnumVal(item.toString()),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall!
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainer,
                            ),
                          ),
                      ],
                    ),
                  );
                },
                popupProps: PopupPropsMultiSelection.dialog(
                  onItemRemoved: (selectedItems, removedItem) {},
                  dialogProps: DialogProps(
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHigh,
                  ),
                  showSearchBox: true,
                  searchFieldProps: const TextFieldProps(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Search Skills',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  title: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                        child: Text(
                      'Expertise Skills',
                      style: Theme.of(context).textTheme.titleLarge,
                    )),
                  ),
                ),
                compareFn: (item1, item2) {
                  return item1 == item2;
                },
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(labelText: 'Expertise Skills'),
                ),
                itemAsString: (item) {
                  return capitalizeEnumVal(item.toString());
                },
                items: (filter, loadProps) {
                  return character.proficientSkills;
                },
                onChanged: (skills) {
                  character.expertiseSkills = skills;
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  if (selectedIndex == 0) {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                    }
                  }
                  Navigator.of(context).pop(character);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.primaryContainer,
                  ),
                  foregroundColor: WidgetStatePropertyAll(
                    Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                child: Text(widget.character == null ? 'Add' : 'Save'),
              ),
            ],
          ),
        ),
      ))),
    );

    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.character == null ? 'Add Character' : 'Edit Character'),
        actions: [
          CircleAvatar(
            radius: 20,
            backgroundImage: (character.imageUrl != null)
                ? NetworkImage(character.imageUrl!)
                : const AssetImage('assets/default-pfp.jpg'),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: content,
    );
  }
}
