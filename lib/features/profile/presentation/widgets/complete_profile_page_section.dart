import 'package:flutter/material.dart';

class CompleteProfilePageSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const CompleteProfilePageSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            )),
        const SizedBox(height: 4),
        Text(subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            )),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}
