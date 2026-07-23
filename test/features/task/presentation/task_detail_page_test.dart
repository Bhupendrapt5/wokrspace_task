import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:team_workspace/core/entities/app_user.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/get_task_by_id.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_event.dart';
import 'package:team_workspace/features/task/presentation/pages/task_detail_page.dart';

class MockGetTaskById extends Mock implements GetTaskById {}

class MockToggleTaskStatus extends Mock implements ToggleTaskStatus {}

Task _buildTask({
  TaskStatus status = TaskStatus.pending,
  AppUser? assignedTo = const AppUser(id: 'user-1', displayName: 'Alice Johnson'),
}) => Task(
  id: '1',
  title: 'Write README',
  description: 'Document setup steps and architecture overview',
  priority: Priority.high,
  dueDate: DateTime(2026, 7, 28),
  status: status,
  assignedTo: assignedTo,
);

void main() {
  late MockGetTaskById mockGetTaskById;
  late MockToggleTaskStatus mockToggleTaskStatus;

  setUpAll(() {
    registerFallbackValue(
      const ToggleTaskStatusParams(
        taskID: '1',
        newStatus: TaskStatus.completed,
      ),
    );
  });

  setUp(() {
    mockGetTaskById = MockGetTaskById();
    mockToggleTaskStatus = MockToggleTaskStatus();
  });

  TaskDetailBloc buildBloc() => TaskDetailBloc(
    getTaskById: mockGetTaskById,
    toggleTaskStatus: mockToggleTaskStatus,
  );

  Widget buildSubject(TaskDetailBloc bloc) => MaterialApp(
    home: BlocProvider.value(value: bloc, child: const TaskDetailPage()),
  );

  testWidgets('renders task details once loaded', (tester) async {
    when(
      () => mockGetTaskById('1'),
    ).thenAnswer((_) async => Result.success(_buildTask()));
    final bloc = buildBloc()..add(const TaskDetailEvent.started('1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(buildSubject(bloc));
    await tester.pumpAndSettle();

    expect(find.text('Write README'), findsOneWidget);
    expect(
      find.text('Document setup steps and architecture overview'),
      findsOneWidget,
    );
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Alice Johnson'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Mark Complete'), findsOneWidget);
  });

  testWidgets('shows Unassigned when the task has no assignee', (
    tester,
  ) async {
    when(() => mockGetTaskById('1')).thenAnswer(
      (_) async => Result.success(_buildTask(assignedTo: null)),
    );
    final bloc = buildBloc()..add(const TaskDetailEvent.started('1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(buildSubject(bloc));
    await tester.pumpAndSettle();

    expect(find.text('Unassigned'), findsOneWidget);
  });

  testWidgets(
    'tapping Mark Complete dispatches the status change and updates the UI',
    (tester) async {
      when(
        () => mockGetTaskById('1'),
      ).thenAnswer((_) async => Result.success(_buildTask()));
      when(() => mockToggleTaskStatus(any())).thenAnswer(
        (_) async =>
            Result.success(_buildTask(status: TaskStatus.completed)),
      );
      final bloc = buildBloc()..add(const TaskDetailEvent.started('1'));
      addTearDown(bloc.close);

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mark Complete'));
      await tester.pumpAndSettle();

      verify(
        () => mockToggleTaskStatus(
          const ToggleTaskStatusParams(
            taskID: '1',
            newStatus: TaskStatus.completed,
          ),
        ),
      ).called(1);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Reopen'), findsOneWidget);
    },
  );

  testWidgets(
    'reopening via the chooser dispatches the chosen target status',
    (tester) async {
      when(() => mockGetTaskById('1')).thenAnswer(
        (_) async =>
            Result.success(_buildTask(status: TaskStatus.completed)),
      );
      when(() => mockToggleTaskStatus(any())).thenAnswer(
        (_) async =>
            Result.success(_buildTask(status: TaskStatus.inProgress)),
      );
      final bloc = buildBloc()..add(const TaskDetailEvent.started('1'));
      addTearDown(bloc.close);

      await tester.pumpWidget(buildSubject(bloc));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reopen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('In Progress'));
      await tester.pumpAndSettle();

      verify(
        () => mockToggleTaskStatus(
          const ToggleTaskStatusParams(
            taskID: '1',
            newStatus: TaskStatus.inProgress,
          ),
        ),
      ).called(1);
    },
  );
}
