import 'package:flutter/material.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

class PriorityChip extends StatelessWidget {
  const PriorityChip({required this.priority, super.key});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (priority) {
      Priority.low => (Colors.green, 'Low'),
      Priority.medium => (Colors.orange, 'Medium'),
      Priority.high => (Colors.red, 'High'),
    };
    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}
