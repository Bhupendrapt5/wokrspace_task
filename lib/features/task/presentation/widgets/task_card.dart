import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:team_workspace/core/theme/app_sizes.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/presentation/widgets/priority_chip.dart';
import 'package:team_workspace/features/task/presentation/widgets/status_chip.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({required this.task, this.onTap, super.key});

  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.symmetric(
      horizontal: AppSizes.lg,
      vertical: AppSizes.chipSpacing,
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PriorityChip(priority: task.priority),
              ],
            ),
            SizedBox(height: AppSizes.xs),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppSizes.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat.yMMMd().format(task.dueDate),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                StatusChip(status: task.status),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
