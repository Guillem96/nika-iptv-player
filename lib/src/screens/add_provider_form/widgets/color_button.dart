import 'package:flutter/material.dart';

class CircleButton extends StatelessWidget {
  final GestureTapCallback onTap;
  final Color color;
  final bool isSelected;

  static const padding = 10.0;
  static const margin = 10.0;

  const CircleButton(
      {super.key,
      required this.color,
      required this.onTap,
      this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    double size = 50.0;

    if (!isSelected) {
      return InkResponse(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(padding),
          margin: const EdgeInsets.all(margin),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );
    } else {
      return Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(padding),
        margin: const EdgeInsets.all(margin),
        decoration: BoxDecoration(
            color: color,
            // shape: BoxShape.circle,
            borderRadius: BorderRadius.circular(size + 30),
            border: Border.all(color: Colors.blueAccent, width: 3)),
      );
    }
  }
}
