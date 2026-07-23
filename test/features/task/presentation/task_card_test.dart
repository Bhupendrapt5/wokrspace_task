import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/presentation/widgets/task_card.dart';

void main() {
  final task = Task(
    id: '1',
    title: 'Write README',
    description: 'Document setup steps and architecture overview',
    priority: Priority.high,
    dueDate: DateTime(2026, 7, 28),
    status: TaskStatus.inProgress,
  );

  testWidgets('renders title, description, priority, due date, and status', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TaskCard(task: task)),
      ),
    );

    expect(find.text('Write README'), findsOneWidget);
    expect(
      find.text('Document setup steps and architecture overview'),
      findsOneWidget,
    );
    expect(find.text('High'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text(DateFormat.yMMMd().format(task.dueDate)), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard(task: task, onTap: () => tapped = true),
        ),
      ),
    );

    await tester.tap(find.byType(TaskCard));

    expect(tapped, isTrue);
  });
}
