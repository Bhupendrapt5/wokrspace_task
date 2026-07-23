import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_state.dart';

class MockCreateTask extends Mock implements CreateTask {}

void main() {
  late MockCreateTask mockCreateTask;

  final createdTask = Task(
    id: '99',
    title: 'New Feature',
    description: 'Implement new feature',
    priority: Priority.high,
    dueDate: DateTime(2026, 9, 2),
  );

  setUpAll(() {
    registerFallbackValue(
      CreateTaskParams(
        title: 'Title',
        description: 'Desc',
        priority: Priority.medium,
        dueDate: DateTime(2026, 9, 1),
      ),
    );
  });

  setUp(() {
    mockCreateTask = MockCreateTask();
  });

  TaskFormBloc buildBloc() => TaskFormBloc(createTask: mockCreateTask);

  group('TaskFormBloc Form Inputs', () {
    blocTest<TaskFormBloc, TaskFormState>(
      'updates title when TaskFormTitleChanged is added',
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskFormEvent.titleChanged('My Task')),
      expect: () => [const TaskFormState.initial(title: 'My Task')],
    );

    blocTest<TaskFormBloc, TaskFormState>(
      'updates description when TaskFormDescriptionChanged is added',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const TaskFormEvent.descriptionChanged('My Description')),
      expect: () => [
        const TaskFormState.initial(description: 'My Description'),
      ],
    );

    blocTest<TaskFormBloc, TaskFormState>(
      'updates priority when TaskFormPriorityChanged is added',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const TaskFormEvent.priorityChanged(Priority.high)),
      expect: () => [const TaskFormState.initial(priority: Priority.high)],
    );
  });

  group('TaskFormBloc Submission', () {
    blocTest<TaskFormBloc, TaskFormState>(
      'emits errorMessage when title is empty on submission',
      build: buildBloc,
      act: (bloc) => bloc.add(const TaskFormEvent.submitted()),
      expect: () => [
        const TaskFormState.initial(errorMessage: 'Title is required.'),
      ],
    );

    blocTest<TaskFormBloc, TaskFormState>(
      'emits errorMessage when description is empty on submission',
      build: buildBloc,
      seed: () => const TaskFormState.initial(title: 'Title'),
      act: (bloc) => bloc.add(const TaskFormEvent.submitted()),
      expect: () => [
        const TaskFormState.initial(
          title: 'Title',
          errorMessage: 'Description is required.',
        ),
      ],
    );

    blocTest<TaskFormBloc, TaskFormState>(
      'emits [isSubmitting: true, createdTask: task] on successful submission',
      setUp: () => when(
        () => mockCreateTask(any()),
      ).thenAnswer((_) async => Result.success(createdTask)),
      build: buildBloc,
      seed: () => const TaskFormState.initial(
        title: 'New Feature',
        description: 'Implement new feature',
        priority: Priority.high,
      ),
      act: (bloc) => bloc.add(const TaskFormEvent.submitted()),
      expect: () => [
        isA<TaskFormState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          true,
        ),
        isA<TaskFormState>()
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having((s) => s.createdTask, 'createdTask', createdTask),
      ],
    );

    blocTest<TaskFormBloc, TaskFormState>(
      'emits [isSubmitting: true, errorMessage: failure] on failed submission',
      setUp: () => when(() => mockCreateTask(any())).thenAnswer(
        (_) async => const Result.failure(Failure.server('Server error')),
      ),
      build: buildBloc,
      seed: () => const TaskFormState.initial(
        title: 'New Feature',
        description: 'Implement new feature',
      ),
      act: (bloc) => bloc.add(const TaskFormEvent.submitted()),
      expect: () => [
        isA<TaskFormState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          true,
        ),
        isA<TaskFormState>()
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having((s) => s.errorMessage, 'errorMessage', 'Server error'),
      ],
    );
  });
}
