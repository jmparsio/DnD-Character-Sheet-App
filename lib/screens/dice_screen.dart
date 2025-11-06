// TODO add advantage and disadvantage

import 'dart:math';
import 'package:final_project/widgets/dice_widget.dart';
import 'package:final_project/widgets/fancy_border.dart';
import 'package:flutter/material.dart';

final _dice = [4, 6, 8, 10, 12, 20, 100];

class DiceScreen extends StatefulWidget {
  const DiceScreen(
      {super.key,
      required this.die,
      required this.num,
      required this.mod,
      this.damage});

  factory DiceScreen.fromStr(String dieStr, {String? damage}) {
    print(dieStr);
    var vals = dieStr.replaceAll(' ', '').split('d');
    vals = [vals[0], ...vals[1].split('+')];
    if (vals.length == 2) vals.add('0');
    return DiceScreen(
        num: int.parse(vals[0]),
        die: int.parse(vals[1]),
        mod: int.parse(vals[2]),
        damage: damage);
  }

  final int die;
  final int num;
  final int mod;
  final String? damage;

  @override
  State<DiceScreen> createState() {
    return _DiceState();
  }
}

class _DiceState extends State<DiceScreen> {
  late final List<(int, int, int)> _rolls;
  int _initialTotal = 0;
  final ScrollController _scrollController = ScrollController();
  late int mod;

  @override
  void initState() {
    _rolls = [
      for (var i = 0; i < widget.num; i++)
        (Random().nextInt(widget.die) + 1, widget.die, i)
    ];
    mod = widget.mod;

    super.initState();
  }

  String getDieStr() {
    Map<int, int> dieCount = {};
    for (var roll in _rolls) {
      dieCount[roll.$2] = (dieCount[roll.$2] ?? 0) + 1;
    }
    return dieCount.entries
            .map((entry) => '${entry.value}d${entry.key}')
            .join(' + ') +
        (mod != 0 ? ' + $mod' : '');
  }

  void reroll() {
    setState(() {
      _initialTotal = 0;
      final highestInt = _rolls.last.$3;
      for (var i = 0; i < _rolls.length; i++) {
        var roll = _rolls[i];
        _rolls[i] = (
          Random().nextInt(roll.$2) + 1,
          roll.$2,
          highestInt + i + 1,
        );
      }
    });
  }

  void addRoll(int val, int total) {
    setState(
      () {
        _initialTotal = total;
        _rolls.add((Random().nextInt(val) + 1, val, _rolls.last.$3 + 1));
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int width = MediaQuery.of(context).size.width.toInt() - 110;
    int total = _rolls.fold(0, (acc, roll) => acc + roll.$1) + mod;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Dice'),
        actions: [
          PopupMenuButton(
              itemBuilder: (context) {
                return [
                  const PopupMenuItem(child: Text('Update Modifier')),
                  PopupMenuItem(
                      child: TextField(
                    keyboardType: TextInputType.number,
                    controller: TextEditingController(text: mod.toString()),
                    onSubmitted: (val) {
                      int? newMod = int.tryParse(val);
                      if (newMod == null) return;
                      setState(() {
                        mod = newMod;
                      });
                      Navigator.pop(context);
                    },
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ))
                ];
              },
              child: const Icon(Icons.plus_one)),
          const SizedBox(width: 10)
        ],
      ),
      body: Center(
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              height: 20,
            ),
            Text('Rolling ${getDieStr()}',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    )),
            const SizedBox(height: 20),
            FancyBorder(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    SizedBox(
                      height: 250,
                      child: Center(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          scrollDirection: Axis.vertical,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            runAlignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (var roll in _rolls)
                                InkWell(
                                  onTap:() {
                                    setState(() {
                                      _rolls.remove(roll);
                                    });
                                  },
                                  child: DiceWidget.fromTuple(roll,
                                      max(min(width ~/ _rolls.length, 230), 50)),
                                )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Spacer(),
                        TweenAnimationBuilder(
                            key: UniqueKey(),
                            duration: const Duration(milliseconds: 1500),
                            tween: IntTween(
                                begin: (_initialTotal -
                                    2 * (total - _initialTotal)),
                                end: total),
                            builder: (context, int value, child) {
                              return Text(
                                'Total: ${value > _initialTotal ? value : _initialTotal}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge!
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                              );
                            }),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: reroll,
                  child: const Text('Reroll'),
                ),
                if (widget.damage != null) ...[
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (context) {
                        return DiceScreen.fromStr(widget.damage!);
                      }));
                    },
                    child: const Text('Roll Damage'),
                  ),
                ]
              ],
            ),
            const SizedBox(height: 20),
            SegmentedButton<int>(
              emptySelectionAllowed: true,
              segments: [
                for (var die in _dice)
                  ButtonSegment(
                    label: Text('d$die', style: const TextStyle(fontSize: 12)),
                    value: die,
                  )
              ],
              selected: const {},
              onSelectionChanged: (val) {
                addRoll(val.first, total);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      )),
    );
  }
}
