import 'package:flutter/material.dart';

class DashBoardGridCardwidget extends StatelessWidget {
  final VoidCallback onTap;
  final bool loading;
  final Color color;
  final String title;
  final String numberValue;
  final IconData icon;
  const DashBoardGridCardwidget({
    required this.onTap,
    required this.color,
    this.loading = false,
    super.key,
    required this.title,
    required this.numberValue,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // on tap
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              color.withAlpha(220),
              color.withAlpha(180),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filled(
              onPressed: () {},
              color: Colors.white,
              highlightColor: Colors.white,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
              ),
              icon: Icon(
                icon,
                color: color, // color from the parameter
              ),
            ),
            const SizedBox(height: 20),
            loading
                ? Container(
                    height: 18,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.white38,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  )
                : Text(
                    numberValue,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Tap to View",
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
