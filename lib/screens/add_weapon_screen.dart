import 'package:dropdown_search/dropdown_search.dart';
import 'package:final_project/db_helpers/dnd_helper.dart';
import 'package:final_project/models/character.dart';
import 'package:final_project/models/weapon.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';

Map<String, String>? weaponsList;

class AddWeaponScreen extends StatefulWidget {
  const AddWeaponScreen({Key? key}) : super(key: key);

  @override
  State<AddWeaponScreen> createState() {
    return _AddWeaponScreenState();
  }
}

class _AddWeaponScreenState extends State<AddWeaponScreen> {
  final dropDownKey = GlobalKey<DropdownSearchState<String>>();
  final formKey = GlobalKey<FormState>();
  bool _customWeapon = false;
  String _url = '';
  Weapon? currentWeapon;

  late String _name;
  late String _dice;
  late String _damageType;
  late List<String> _properties;
  bool _proficient = false;
  Ability _ability = Ability.strength;

  void addWeapon() async {
    Weapon w;
    if (_customWeapon) {
      if (formKey.currentState!.validate()) {
        formKey.currentState!.save();

        w = Weapon(
          name: _name,
          dice: _dice,
          damageType: _damageType,
          properties: _properties,
        );
      } else {
        return;
      }
    } else {
      w = await weaponFromPath(_url);
    }
    w.ability = _ability;
    w.proficient = _proficient;
    Navigator.pop(context, w);
  }

  void customize() async {
    if (dropDownKey.currentState!.getSelectedItem != null) {
      currentWeapon = await weaponFromPath(_url);
    }
    setState(() {
      _customWeapon = true;
    });
  }

  @override
  void initState() {
    super.initState();
    if (weaponsList == null) {
      getAllWeapons().then((value) {
        setState(() {
          weaponsList = value;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (weaponsList == null) {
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
              labelText: 'Add weapon by name',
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
            return weaponsList!.keys
                .where((element) =>
                    element.toLowerCase().contains(filter.toLowerCase()))
                .toList();
          },
          onChanged: (value) {
            setState(() {
              _url = weaponsList![value]!;
            });
          },
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Proficiency: '),
            Checkbox(
                value: _proficient,
                onChanged: (value) {
                  setState(() {
                    _proficient = value!;
                  });
                }),
            DropdownMenu<Ability>(
              dropdownMenuEntries: [
                for (var ability in Ability.values)
                  DropdownMenuEntry(
                    value: ability,
                    label: capitalizeEnumVal(ability.toString()),
                  )
              ],
              initialSelection: _ability,
              onSelected: (value) {
                _ability = value!;
              },
            )
          ],
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: addWeapon,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: const Text("Add weapon"),
        ),
        TextButton(
            onPressed: customize,
            child: Text(
                _url != '' ? 'Customize this weapon' : 'Add custom Weapon')),
      ],
    );

    if (_customWeapon) {
      content = Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Name'),
                initialValue: currentWeapon != null ? currentWeapon!.name : '',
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
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Dice'),
                initialValue: currentWeapon != null ? currentWeapon!.dice : '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter dice';
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _dice = newValue!;
                },
              ),
              TextFormField(
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Damage Type'),
                initialValue:
                    currentWeapon != null ? currentWeapon!.damageType : '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a damage type';
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _damageType = newValue!;
                },
              ),
              TextFormField(
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Properties'),
                initialValue: currentWeapon != null
                    ? currentWeapon!.properties.join(', ')
                    : '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter properties';
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _properties =
                      newValue!.split(',').map((e) => e.trim()).toList();
                },
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Proficiency: '),
                  Checkbox(
                      value: _proficient,
                      onChanged: (value) {
                        setState(() {
                          _proficient = value!;
                        });
                      }),
                  DropdownMenu<Ability>(
                    dropdownMenuEntries: [
                      for (var ability in Ability.values)
                        DropdownMenuEntry(
                          value: ability,
                          label: ability.toString().split('.').last,
                        )
                    ],
                    initialSelection: _ability,
                    onSelected: (value) {
                      _ability = value!;
                    },
                  )
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              ElevatedButton(
                onPressed: addWeapon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: const Text("Add"),
              ),
              TextButton(
                  onPressed: () {
                    setState(() {
                      currentWeapon = null;
                      _url = '';
                      _customWeapon = false;
                    });
                  },
                  child: const Text('Add weapon by name')),
            ],
          ));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Weapon'),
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
