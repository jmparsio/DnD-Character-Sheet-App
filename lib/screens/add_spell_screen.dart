import 'package:dropdown_search/dropdown_search.dart';
import 'package:final_project/db_helpers/dnd_helper.dart';
import 'package:final_project/models/spell.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';

Map<String, String>? spellsList;

enum SpellType {
  attackSave('Attack Spell with saving throw'),
  attackRoll('Attack Spell with roll'),
  nonAttackRoll('Non-attack spell with roll'),
  nonAttackNoRoll('Non-attack spell without roll');

  const SpellType(this.text);

  final String text;
}

class AddSpellScreen extends StatefulWidget {
  const AddSpellScreen({Key? key}) : super(key: key);

  @override
  State<AddSpellScreen> createState() {
    return _AddSpellScreenState();
  }
}

class _AddSpellScreenState extends State<AddSpellScreen> {
  final dropDownKey = GlobalKey<DropdownSearchState<String>>();
  final formKey = GlobalKey<FormState>();
  bool _customSpell = false;
  SpellType _spellType = SpellType.nonAttackNoRoll;
  String _url = '';
  Spell? currentSpell;

  late String _name;
  late String _description;
  late int _level;
  late String _components;
  late String _range;
  late String _duration;
  late String _castingTime;
  late String? _higherLevel;
  late String? _dice;
  late String? _dicePerLevel;

  void addSpell() async {
    if (_customSpell) {
      if (formKey.currentState!.validate()) {
        formKey.currentState!.save();

        List<String>? higherLevelDice;

        if (_higherLevel != null) {
          higherLevelDice = [];
          int initialNum = int.parse(_dice!.split('d')[0]);
          int extraDicePerLevel = int.parse(_dicePerLevel!.split('d')[0]);
          for (var i = _level; i <= 10; i++) {
            "${initialNum + extraDicePerLevel * (i - _level)}d${_dice!.split('d')[1]}";
          }
        }

        Navigator.pop(
            context,
            Spell(
              name: _name,
              description: _description,
              level: _level,
              components: _components,
              range: _range,
              duration: _duration,
              castingTime: _castingTime,
              higherLevel: _higherLevel,
              higherLevelDice: higherLevelDice,
              attackRoll: _spellType == SpellType.attackRoll,
            ));
      }
    } else {
      Spell spell = await spellFromPath(_url);
      Navigator.pop(context, spell);
    }
  }

  void customize() async {
    if (dropDownKey.currentState!.getSelectedItem != null) {
      currentSpell = await spellFromPath(_url);
      _spellType = currentSpell!.attackRoll
          ? SpellType.attackRoll
          : currentSpell!.higherLevelDice != null
              ? SpellType.attackSave
              : SpellType.nonAttackNoRoll;
    }
    setState(() {
      _customSpell = true;
    });
  }

  String _getExtraDicePerLevel() {
    try {
      int initialDice =
          int.parse(currentSpell!.higherLevelDice![0].split('d')[0]);
      int extraDice =
          int.parse(currentSpell!.higherLevelDice![1].split('d')[0]);
      String dice =
          currentSpell!.higherLevelDice![0].split('d')[1].split('+')[0].trim();
      return '${extraDice - initialDice}d$dice';
    } catch (e) {
      return '';
    }
  }

  @override
  void initState() {
    super.initState();
    if (spellsList == null) {
      getAllSpells().then((value) {
        setState(() {
          spellsList = value;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (spellsList == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    Widget content = Column(
      children: [
        const SizedBox(height: 15),
        DropdownSearch<String>(
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              autofocus: true,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              decoration: InputDecoration(
                hintText: 'Search...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ),
          ),
          key: dropDownKey,
          decoratorProps: DropDownDecoratorProps(
            decoration: InputDecoration(
              labelText: 'Add spell by name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            baseStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          items: (filter, loadProps) {
            return spellsList!.keys
                .where((element) =>
                    element.toLowerCase().contains(filter.toLowerCase()))
                .toList();
          },
          onChanged: (value) {
            setState(() {
              _url = spellsList![value]!;
            });
          },
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: addSpell,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: const Text("Add spell"),
        ),
        TextButton(
            onPressed: customize,
            child:
                Text(_url != '' ? 'Customize this spell' : 'Add custom Spell')),
      ],
    );

    if (_customSpell) {
      content = Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                textInputAction: TextInputAction.next,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Name'),
                initialValue: currentSpell != null ? currentSpell!.name : '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _name = newValue!;
                },
              ),
              TextFormField(
                textInputAction: TextInputAction.next,
                maxLines: 5,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Description'),
                initialValue:
                    currentSpell != null ? currentSpell!.description : '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _description = newValue!;
                },
              ),
              Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Level'),
                      keyboardType: TextInputType.number,
                      initialValue: currentSpell != null
                          ? currentSpell!.level.toString()
                          : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a level';
                        } else if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        } else if (int.parse(value) < 0 ||
                            int.parse(value) > 9) {
                          return 'Please enter a number between 0 and 9';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _level = int.parse(newValue!);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 70,
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Range'),
                      initialValue:
                          currentSpell != null ? currentSpell!.range : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a range';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _range = newValue!;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration:
                          const InputDecoration(labelText: 'Components'),
                      initialValue:
                          currentSpell != null ? currentSpell!.components : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter components';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _components = newValue!;
                      },
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Duration'),
                      initialValue:
                          currentSpell != null ? currentSpell!.duration : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a duration';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _duration = newValue!;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration:
                          const InputDecoration(labelText: 'Casting Time'),
                      initialValue:
                          currentSpell != null ? currentSpell!.castingTime : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a casting time';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _castingTime = newValue!;
                      },
                    ),
                  ),
                ],
              ),
              TextFormField(
                textInputAction: TextInputAction.done,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Higher Level'),
                initialValue:
                    currentSpell != null ? currentSpell!.higherLevel : '',
                onSaved: (newValue) {
                  _higherLevel = newValue;
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: PopupMenuButton<SpellType>(
                    itemBuilder: (context) {
                      return [
                        const PopupMenuItem(
                          value: SpellType.attackSave,
                          child: Text('Attack Spell with saving throw'),
                        ),
                        const PopupMenuItem(
                          value: SpellType.attackRoll,
                          child: Text('Attack Spell with roll'),
                        ),
                        const PopupMenuItem(
                          value: SpellType.nonAttackRoll,
                          child: Text('Non-attack spell with roll'),
                        ),
                        const PopupMenuItem(
                          value: SpellType.nonAttackNoRoll,
                          child: Text('Non-attack spell without roll'),
                        ),
                      ];
                    },
                    onSelected: (value) {
                      setState(() {
                        _spellType = value;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _spellType.text,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        Icon(
                          Icons.arrow_drop_down,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ],
                    )),
              ),
              if (_spellType == SpellType.attackSave ||
                  _spellType == SpellType.attackRoll)
                Row(children: [
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Damage'),
                      initialValue: currentSpell != null
                          ? currentSpell!.higherLevelDice != null
                              ? currentSpell!.higherLevelDice![0]
                              : ''
                          : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a damage dice value';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _dice = newValue;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.done,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(
                          labelText: 'Dice per extra level'),
                      initialValue: currentSpell != null
                          ? currentSpell!.higherLevelDice != null
                              ? _getExtraDicePerLevel()
                              : ''
                          : '',
                      onSaved: (newValue) {
                        _dicePerLevel = newValue ?? '0';
                      },
                    ),
                  )
                ]),
              if (_spellType == SpellType.nonAttackRoll)
                Row(children: [
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.next,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(
                          labelText: 'Dice',
                          hintText: "ex. 2d6 + 2, 1d20 + mod"),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a damage dice value';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _dice = newValue;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                textInputAction: TextInputAction.done,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(
                          labelText: 'Dice per extra level'),
                      onSaved: (newValue) {
                        _dicePerLevel = newValue ?? '0';
                      },
                    ),
                  )
                ]),
              const SizedBox(
                height: 20,
              ),
              ElevatedButton(
                onPressed: addSpell,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: const Text("Add"),
              ),
              TextButton(onPressed: () {
                setState(() {
                  currentSpell = null;
                  _url = '';
                  _customSpell = false;
                });
              }, child: const Text('Add spell by name')),
            ],
          ));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Spell'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: SingleChildScrollView(child: FancyBorder(child: content)),
        ),
      ),
    );
  }
}
