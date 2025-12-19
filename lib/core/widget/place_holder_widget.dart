import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PlaceHolderWidget extends StatelessWidget {
  final String title;
  final String message;
  final String svgPath;
  const PlaceHolderWidget({
    super.key,
    this.title = "",
    this.message = "",
    required this.svgPath,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              svgPath,
              fit: BoxFit.contain,
              height: 200,
              width: 200,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
