import 'package:flutter/material.dart';

class DividerWithLabel extends StatelessWidget {
  const DividerWithLabel({super.key, required this.label});
  final String label;

  @override
  Widget build(final BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(thickness: 1, color: Colors.grey[400]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: Divider(thickness: 1, color: Colors.grey[400]),
        ),
      ],
    );
  }
}
