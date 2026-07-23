import 'package:flutter/material.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      TaskStatus.pending => 'Pending',
      TaskStatus.inProgress => 'In Progress',
      TaskStatus.completed => 'Completed',
    };
    return Chip(label: Text(label), visualDensity: VisualDensity.compact);
  }
}
