import 'package:flutter/material.dart';

import '../theme.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.stars,
    this.size = 22,
    this.activeColor,
  });

  final int stars;
  final double size;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;
    final filledColor = activeColor ?? palette.starFilled;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final filled = index < stars;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? filledColor : palette.locked,
        );
      }),
    );
  }
}