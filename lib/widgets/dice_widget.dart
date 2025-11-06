import 'package:flutter/material.dart';

final _dice_colors = {
  4: Colors.red,
  6: Colors.orange,
  8: Colors.yellow,
  10: Colors.green,
  12: Colors.blue,
  20: Colors.purple,
  100: Colors.pink,
};

class DiceWidget extends StatelessWidget {
  const DiceWidget({super.key, required this.roll, required this.die, this.diameter = 50});

  factory DiceWidget.fromTuple((int, int, int) roll, int diameter) {
    return DiceWidget(roll: roll.$1, die: roll.$2, key: ValueKey(roll.$3), diameter: diameter);
  }

  final int roll;
  final int die;
  final int diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter.toDouble(),
      height: diameter.toDouble(),
      decoration: BoxDecoration(
        color: _dice_colors[die],
        borderRadius: BorderRadius.circular(diameter / 2),
      ),
      padding: const EdgeInsets.all(10),
      child: Center(
        child: TweenAnimationBuilder(
            duration: const Duration(seconds: 1),
            tween: IntTween(begin: 20, end: 0),
            builder: (context, value, child) {
              return Text(
                ((value * 113 + roll - 1) % die + 1).toString(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              );
            }),
      ),
    );
  }
}
