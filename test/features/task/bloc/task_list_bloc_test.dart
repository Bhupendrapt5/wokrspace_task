import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/get_tasks.dart';
import 'package:team_workspace/features/task/domain/usecases/get_tasks_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_state.dart';

class MockGetTasks extends Mock implements GetTasks {}

Task _buildTask(String id) => Task(
  id: id,
  title: 'Task $id',
  description: 'Description $id',
  priority: Priority.medium,
  dueDate: DateTime(2026, 8, 25),
);

void main() {
  late MockGetTasks mockGetTasks;

  final pageOneTasks = [_buildTask('1'), _buildTask('2')];
  final pageTwoTasks = [_buildTask('3')];

  setUpAll(() {
    registerFallbackValue(const GetTasksParams(page: 1, pageSize: 10));
  });

  setUp(() {
    mockGetTasks = MockGetTasks();
  });

  TaskListBloc buildBloc() => TaskListBloc(getTasks: mockGetTasks);

  group('TaskListStarted', () {
    blocTest<TaskListBloc, TaskListState>(
      'emits [loading, loaded] when the first page loads successfully',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => Result.success(
          PaginatedResult(items: pageOneTasks, hasReachedMax: false),
        ),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskListEvent.started()),
      expect: () => [
        const TaskListState.loading(),
        TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'emits [loading, error] when the first page fails',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => const Result.failure(Failure.network('No connection')),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskListEvent.started()),
      expect: () => [
        const TaskListState.loading(),
        const TaskListState.error('No connection'),
      ],
    );
  });

  group('TaskListRetryRequested', () {
    blocTest<TaskListBloc, TaskListState>(
      'reloads the first page after an initial failure',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => Result.success(
          PaginatedResult(items: pageOneTasks, hasReachedMax: false),
        ),
      ),
      build: buildBloc,
      seed: () => const TaskListState.error('No connection'),
      act: (bloc) => bloc.add(const TaskListEvent.retryRequested()),
      expect: () => [
        const TaskListState.loading(),
        TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      ],
    );
  });

  group('TaskListNextPageRequested', () {
    blocTest<TaskListBloc, TaskListState>(
      'appends the next page and updates hasReachedMax',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => Result.success(
          PaginatedResult(items: pageTwoTasks, hasReachedMax: true),
        ),
      ),
      build: buildBloc,
      seed: () =>
          TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      act: (bloc) => bloc.add(const TaskListEvent.nextPageRequested()),
      expect: () => [
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: false,
          isLoadingMore: true,
        ),
        TaskListState.loaded(
          tasks: [...pageOneTasks, ...pageTwoTasks],
          hasReachedMax: true,
        ),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'keeps the existing tasks and sets backgroundError on failure',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => const Result.failure(Failure.server('Server error')),
      ),
      build: buildBloc,
      seed: () =>
          TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      act: (bloc) => bloc.add(const TaskListEvent.nextPageRequested()),
      expect: () => [
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: false,
          isLoadingMore: true,
        ),
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: false,
          backgroundError: 'Server error',
        ),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'does nothing when hasReachedMax is already true',
      build: buildBloc,
      seed: () =>
          TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: true),
      act: (bloc) => bloc.add(const TaskListEvent.nextPageRequested()),
      expect: () => <TaskListState>[],
      verify: (_) => verifyNever(() => mockGetTasks(any())),
    );
  });

  group('TaskListRefreshRequested', () {
    blocTest<TaskListBloc, TaskListState>(
      'replaces the task list on success',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => Result.success(
          PaginatedResult(items: pageTwoTasks, hasReachedMax: true),
        ),
      ),
      build: buildBloc,
      seed: () =>
          TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      act: (bloc) => bloc.add(const TaskListEvent.refreshRequested()),
      expect: () => [
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: false,
          isRefreshing: true,
        ),
        TaskListState.loaded(tasks: pageTwoTasks, hasReachedMax: true),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'keeps the old list and sets backgroundError on failure',
      setUp: () => when(() => mockGetTasks(any())).thenAnswer(
        (_) async => const Result.failure(Failure.network('No connection')),
      ),
      build: buildBloc,
      seed: () =>
          TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      act: (bloc) => bloc.add(const TaskListEvent.refreshRequested()),
      expect: () => [
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: false,
          isRefreshing: true,
        ),
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: false,
          backgroundError: 'No connection',
        ),
      ],
    );
  });

  group('TaskListTaskUpdated', () {
    blocTest<TaskListBloc, TaskListState>(
      'replaces the matching task while loaded',
      build: buildBloc,
      seed: () =>
          TaskListState.loaded(tasks: pageOneTasks, hasReachedMax: false),
      act: (bloc) => bloc.add(
        TaskListEvent.taskUpdated(
          pageOneTasks.first.copyWith(status: TaskStatus.completed),
        ),
      ),
      expect: () => [
        TaskListState.loaded(
          tasks: [
            pageOneTasks.first.copyWith(status: TaskStatus.completed),
            pageOneTasks[1],
          ],
          hasReachedMax: false,
        ),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'does nothing when the state is not loaded',
      build: buildBloc,
      seed: () => const TaskListState.loading(),
      act: (bloc) => bloc.add(
        TaskListEvent.taskUpdated(
          pageOneTasks.first.copyWith(status: TaskStatus.completed),
        ),
      ),
      expect: () => <TaskListState>[],
    );
  });

  group('Search and Filters', () {
    blocTest<TaskListBloc, TaskListState>(
      'fetches tasks with searchQuery on TaskListSearchQueryChanged',
      setUp: () =>
          when(
            () => mockGetTasks(
              const GetTasksParams(page: 1, pageSize: 10, searchQuery: 'bug'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              PaginatedResult(items: pageOneTasks, hasReachedMax: true),
            ),
          ),
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskListEvent.searchQueryChanged('bug')),
      expect: () => [
        const TaskListState.loading(),
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: true,
          searchQuery: 'bug',
        ),
      ],
      verify: (_) {
        verify(
          () => mockGetTasks(
            const GetTasksParams(page: 1, pageSize: 10, searchQuery: 'bug'),
          ),
        ).called(1);
      },
    );

    blocTest<TaskListBloc, TaskListState>(
      'fetches tasks with statusFilter on TaskListStatusFilterChanged',
      setUp: () =>
          when(
            () => mockGetTasks(
              const GetTasksParams(
                page: 1,
                pageSize: 10,
                statusFilter: TaskStatus.pending,
              ),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              PaginatedResult(items: pageOneTasks, hasReachedMax: true),
            ),
          ),
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const TaskListEvent.statusFilterChanged(TaskStatus.pending)),
      expect: () => [
        const TaskListState.loading(),
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: true,
          statusFilter: TaskStatus.pending,
        ),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'fetches tasks with priorityFilter on TaskListPriorityFilterChanged',
      setUp: () =>
          when(
            () => mockGetTasks(
              const GetTasksParams(
                page: 1,
                pageSize: 10,
                priorityFilter: Priority.high,
              ),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              PaginatedResult(items: pageOneTasks, hasReachedMax: true),
            ),
          ),
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const TaskListEvent.priorityFilterChanged(Priority.high)),
      expect: () => [
        const TaskListState.loading(),
        TaskListState.loaded(
          tasks: pageOneTasks,
          hasReachedMax: true,
          priorityFilter: Priority.high,
        ),
      ],
    );
  });
}
