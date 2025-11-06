import 'package:flutter/material.dart';
import '../../themes/colors.dart';

class LinearLoader extends StatelessWidget {
  final double height;
  final Color? color;

  const LinearLoader({Key? key, this.height = 4.0, this.color})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LinearProgressIndicator(
        color: color ?? AppColors.primary,
        backgroundColor: AppColors.lightGrey,
      ),
    );
  }
}
