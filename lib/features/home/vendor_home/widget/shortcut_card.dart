
import 'package:flutter/material.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';

class DashboardShortcutCard extends StatelessWidget {
  final String lable;
  final IconData icon;
  final Color color;
  final GestureTapCallback onTap;
  const DashboardShortcutCard({
    super.key,
    required this.lable,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DefaultStyledContainer(
        child: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(12),
            child: Center(
                child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Icon(
                  icon,
                  // color: Colors.white,
                ),
                Text(
                  lable,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    // color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ))),
      ),
    );
  }
}
