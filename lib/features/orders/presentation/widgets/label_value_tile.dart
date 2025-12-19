import 'package:flutter/cupertino.dart';

class LabelValueTile extends StatelessWidget {
  final Widget label;
  final Widget value;

  const LabelValueTile({required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          label,
          value,
        ],
      ),
    );
  }
}

extension StringToText on String{
  
}
