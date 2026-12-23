import 'package:flutter/material.dart';

import 'app_theme.dart';

class FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const FilterButton({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: isSelected ? Colors.green : Colors.white,
            foregroundColor: isSelected ? Colors.white : Colors.green,
            side: BorderSide(color: isSelected ? Colors.green : borderColor),
            padding: const EdgeInsets.symmetric(horizontal: 2),
          ),
          child: Text(label, style: const TextStyle(fontSize: 11)),
        ),
      ),
    );
  }
}