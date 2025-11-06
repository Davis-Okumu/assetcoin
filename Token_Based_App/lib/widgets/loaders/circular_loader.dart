import 'package:flutter/material.dart';
import '../../themes/colors.dart';

class CircularLoader extends StatelessWidget {
  final double size;
  final Color? color;

  const CircularLoader({Key? key, this.size = 50.0, this.color})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          color: color ?? AppColors.primary,
          strokeWidth: 4.0,
        ),
      ),
    );
  }
}
