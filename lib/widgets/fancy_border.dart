import 'package:flutter/material.dart';
import 'package:morphable_shape/morphable_shape.dart';

class FancyBorder extends StatelessWidget{
  const FancyBorder({super.key, required this.child, this.backroundColor, this.horizontalPadding = 20, this.verticalPadding = 10});

  final Widget child;
  final Color? backroundColor;
  final double horizontalPadding;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.symmetric(vertical: verticalPadding, horizontal: horizontalPadding),
      decoration: ShapeDecoration(
        color: backroundColor ?? Theme.of(context).colorScheme.surfaceContainer,
        shape: RectangleShapeBorder(
          border: DynamicBorderSide(
            color: Theme.of(context).colorScheme.onSurface,
            width: 2,
            style: BorderStyle.solid
          ),
          borderRadius: const DynamicBorderRadius.all(
            DynamicRadius.circular(Length(15))
          ),
          cornerStyles: const RectangleCornerStyles.all(
            CornerStyle.concave
          )
        ),
      ),
      child: child,
    );
  }
}