import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/get_task_by_id.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_state.dart';

class MockGetTaskById extends Mock implements GetTaskById {}

class MockToggleTaskStatus extends Mock implements ToggleTaskStatus {}

Task _buildTask({TaskStatus status = TaskStatus.pending}) => Task(
  id: '1',
  title: 'Task 1',
  description: 'Description 1',
  priority: Priority.medium,
  dueDate: DateTime(2026, 8, 25),
  status: status,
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

  group('TaskDetailStarted', () {
    blocTest<TaskDetailBloc, TaskDetailState>(
      'emits [loading, loaded] when the task loads successfully',
      setUp: () => when(
        () => mockGetTaskById('1'),
      ).thenAnswer((_) async => Result.success(_buildTask())),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskDetailEvent.started('1')),
      expect: () => [
        const TaskDetailState.loading(),
        TaskDetailState.loaded(task: _buildTask()),
      ],
    );

    blocTest<TaskDetailBloc, TaskDetailState>(
      'emits [loading, error] when the fetch fails',
      setUp: () => when(() => mockGetTaskById('1')).thenAnswer(
        (_) async => const Result.failure(Failure.server('Task not found.')),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskDetailEvent.started('1')),
      expect: () => [
        const TaskDetailState.loading(),
        const TaskDetailState.error('Task not found.'),
      ],
    );
  });

  group('TaskDetailRetryRequested', () {
    blocTest<TaskDetailBloc, TaskDetailState>(
      'refetches using the remembered task id after an initial failure',
      setUp: () => when(() => mockGetTaskById('1')).thenAnswer(
        (_) async => const Result.failure(Failure.server('Task not found.')),
      ),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const TaskDetailEvent.started('1'))
        ..add(const TaskDetailEvent.retryRequested()),
      expect: () => [
        const TaskDetailState.loading(),
        const TaskDetailState.error('Task not found.'),
        const TaskDetailState.loading(),
        const TaskDetailState.error('Task not found.'),
      ],
      verify: (_) => verify(() => mockGetTaskById('1')).called(2),
    );
  });

  group('TaskDetailMarkCompletedRequested', () {
    blocTest<TaskDetailBloc, TaskDetailState>(
      'optimistically completes the task and confirms on success',
      setUp: () => when(() => mockToggleTaskStatus(any())).thenAnswer(
        (_) async => Result.success(_buildTask(status: TaskStatus.completed)),
      ),
      build: buildBloc,
      seed: () => TaskDetailState.loaded(task: _buildTask()),
      act: (bloc) => bloc.add(const TaskDetailEvent.markCompletedRequested()),
      expect: () => [
        TaskDetailState.loaded(
          task: _buildTask(status: TaskStatus.completed),
          isUpdating: true,
        ),
        TaskDetailState.loaded(task: _buildTask(status: TaskStatus.completed)),
      ],
      verify: (_) => verify(
        () => mockToggleTaskStatus(
          const ToggleTaskStatusParams(
            taskID: '1',
            newStatus: TaskStatus.completed,
          ),
        ),
      ).called(1),
    );

    blocTest<TaskDetailBloc, TaskDetailState>(
      'rolls back to the previous status and surfaces an error on failure',
      setUp: () => when(() => mockToggleTaskStatus(any())).thenAnswer(
        (_) async => const Result.failure(Failure.network('No connection')),
      ),
      build: buildBloc,
      seed: () => TaskDetailState.loaded(task: _buildTask()),
      act: (bloc) => bloc.add(const TaskDetailEvent.markCompletedRequested()),
      expect: () => [
        TaskDetailState.loaded(
          task: _buildTask(status: TaskStatus.completed),
          isUpdating: true,
        ),
        TaskDetailState.loaded(
          task: _buildTask(),
          updateError: 'No connection',
        ),
      ],
    );

    blocTest<TaskDetailBloc, TaskDetailState>(
      'does nothing when an update is already in flight',
      build: buildBloc,
      seed: () => TaskDetailState.loaded(task: _buildTask(), isUpdating: true),
      act: (bloc) => bloc.add(const TaskDetailEvent.markCompletedRequested()),
      expect: () => <TaskDetailState>[],
      verify: (_) => verifyNever(() => mockToggleTaskStatus(any())),
    );
  });

  group('TaskDetailReopenRequested', () {
    for (final target in [TaskStatus.pending, TaskStatus.inProgress]) {
      blocTest<TaskDetailBloc, TaskDetailState>(
        'optimistically reopens to $target and confirms on success',
        setUp: () => when(
          () => mockToggleTaskStatus(any()),
        ).thenAnswer((_) async => Result.success(_buildTask(status: target))),
        build: buildBloc,
        seed: () => TaskDetailState.loaded(
          task: _buildTask(status: TaskStatus.completed),
        ),
        act: (bloc) => bloc.add(TaskDetailEvent.reopenRequested(target)),
        expect: () => [
          TaskDetailState.loaded(
            task: _buildTask(status: target),
            isUpdating: true,
          ),
          TaskDetailState.loaded(task: _buildTask(status: target)),
        ],
      );
    }
  });
}
