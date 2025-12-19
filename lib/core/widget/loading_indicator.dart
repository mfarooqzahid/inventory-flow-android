import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final Color color;
  final double raduis;
  const LoadingIndicator({
    super.key,
    this.color = Colors.black,
    this.raduis = 50,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: raduis,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: color,
        strokeCap: StrokeCap.round,
      ),
    );
  }
}
