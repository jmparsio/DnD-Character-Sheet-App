import 'package:final_project/models/character.dart';
import 'package:final_project/models/item.dart';
import 'package:flutter/material.dart';

import '../widgets/fancy_border.dart';

class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key, required this.character});

  final Character character;

  @override
  _ItemScreenState createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  Map<Item, bool> _isEditing = {};

  @override
  Widget build(BuildContext context) {
    if (widget.character.items.isNotEmpty) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(8),
        child: FancyBorder(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Row(
                children: [
                  SizedBox(width: 4),
                  Expanded(child: Text('Item')),
                  SizedBox(width: 38, child: Text('#')),
                  SizedBox(width: 83, child: Text('Value')),
                  SizedBox(width: 83, child: Text('Weight')),
                ],
              ),
              for (var item in widget.character.items)
                Dismissible(
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Theme.of(context).colorScheme.error,
                    ),
                    child: const Icon(Icons.delete),
                  ),
                  key: ValueKey(item),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                              padding: const EdgeInsets.all(4),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                              ),
                              child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Text(item.name))),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isEditing[item] = true;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Theme.of(context).colorScheme.surfaceContainerHigh,
                            ),
                            width: 30,
                            child: _isEditing[item] == true
                                ? TextField(
                                    autofocus: true,
                                    keyboardType: TextInputType.number,
                                    onSubmitted: (newValue) {
                                      setState(() {
                                        item.quantity = int.parse(newValue);
                                        _isEditing[item] = false;
                                      });
                                    },
                                    onEditingComplete: () {
                                      setState(() {
                                        _isEditing[item] = false;
                                      });
                                    },
                                  )
                                : Text(item.quantity.toString()),
                          ),
                        ),
                        Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Theme.of(context).colorScheme.surfaceContainerHigh,
                            ),
                            width: 75,
                            child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text('${item.value} ${item.unit.toString().split('.').last}'))),
                        Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Theme.of(context).colorScheme.surfaceContainerHigh,
                            ),
                            width: 75,
                            child: Text(item.weight.toString())),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ));
    } else {
      return const Center(child: Text('No items available'));
    }
  }
}