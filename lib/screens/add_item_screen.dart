import 'package:dropdown_search/dropdown_search.dart';
import 'package:final_project/db_helpers/dnd_helper.dart';
import 'package:final_project/models/item.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';

Map<String, String>? itemsList;

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({Key? key}) : super(key: key);

  @override
  State<AddItemScreen> createState() {
    return _AddItemScreenState();
  }
}

class _AddItemScreenState extends State<AddItemScreen> {
  final dropDownKey = GlobalKey<DropdownSearchState<String>>();
  final formKey = GlobalKey<FormState>();
  bool _customItem = false;
  String _url = '';
  Item? currentItem;

  late String _name;
  late String _description;
  late Unit _unit;
  late int _value;
  late int _weight;
  late int _quantity;

  void addItem() async {
    if (_customItem) {
      if (formKey.currentState!.validate()) {
        formKey.currentState!.save();

        Navigator.pop(
            context,
            Item(
              name: _name,
              description: _description,
              unit: _unit,
              value: _value,
              weight: _weight,
              quantity: _quantity,
            ));
      }
    } else {
      Item item = await itemFromPath(_url);
      Navigator.pop(context, item);
    }
  }

  void customize() async {
    if (dropDownKey.currentState!.getSelectedItem != null) {
      currentItem = await itemFromPath(_url);
    }
    setState(() {
      _customItem = true;
    });
  }

  @override
  void initState() {
    super.initState();
    if (itemsList == null) {
      getAllItems().then((value) {
        setState(() {
          itemsList = value;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (itemsList == null) {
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
              labelText: 'Add item by name',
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
            return itemsList!.keys
                .where((element) =>
                    element.toLowerCase().contains(filter.toLowerCase()))
                .toList();
          },
          onChanged: (value) {
            setState(() {
              _url = itemsList![value]!;
            });
          },
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: addItem,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: const Text("Add item"),
        ),
        TextButton(
            onPressed: customize,
            child: Text(_url != '' ? 'Customize this item' : 'Add custom Item')),
      ],
    );

    if (_customItem) {
      content = Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Name'),
                initialValue: currentItem != null ? currentItem!.name : '',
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
                maxLines: 5,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                decoration: const InputDecoration(labelText: 'Description'),
                initialValue:
                    currentItem != null ? currentItem!.description : '',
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
                  Expanded(
                    child: TextFormField(
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Value'),
                      keyboardType: TextInputType.number,
                      initialValue:
                          currentItem != null ? currentItem!.value.toString() : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a value';
                        } else if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _value = int.parse(newValue!);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Weight'),
                      keyboardType: TextInputType.number,
                      initialValue:
                          currentItem != null ? currentItem!.weight.toString() : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a weight';
                        } else if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _weight = int.parse(newValue!);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                      decoration: const InputDecoration(labelText: 'Quantity'),
                      keyboardType: TextInputType.number,
                      initialValue:
                          currentItem != null ? currentItem!.quantity.toString() : '',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a quantity';
                        } else if (int.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _quantity = int.parse(newValue!);
                      },
                    ),
                  ),
                ],
              ),
              DropdownButtonFormField<Unit>(
                decoration: const InputDecoration(labelText: 'Unit'),
                value: currentItem != null ? currentItem!.unit : Unit.gp,
                items: Unit.values.map((Unit unit) {
                  return DropdownMenuItem<Unit>(
                    value: unit,
                    child: Text(unit.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (Unit? newValue) {
                  setState(() {
                    _unit = newValue!;
                  });
                },
                onSaved: (newValue) {
                  _unit = newValue!;
                },
              ),
              const SizedBox(
                height: 20,
              ),
              ElevatedButton(
                onPressed: addItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: const Text("Add"),
              ),
              TextButton(
                  onPressed: () {
                    setState(() {
                      currentItem = null;
                      _url = '';
                      _customItem = false;
                    });
                  },
                  child: const Text('Add item by name')),
            ],
          ));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: SingleChildScrollView(
              child: FancyBorder(
                  child: Column(
            children: [
              content,
            ],
          ))),
        ),
      ),
    );
  }
}