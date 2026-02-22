// ─── Bottom Nav Bar ───────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/layout/data/nav_item_model.dart';
import 'package:wrattel/features/layout/ui/widgets/nav_item.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key, 
    required this.selectedIndex,
    required this.items,
    required this.onItemTapped,
  });

  final int selectedIndex;
  final List<NavItemModel> items;
  final ValueChanged<int> onItemTapped;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: items.asMap().entries.map((entry) {
              return Flexible(
                child: NavItem(
                  data: entry.value,
                  isSelected: selectedIndex == entry.key,
                  onTap: () => onItemTapped(entry.key),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}