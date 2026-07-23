import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';
import 'package:team_workspace/features/task/domain/usecases/update_task.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository mockRepository;
  late UpdateTask usecase;

  final task = Task(
    id: '1',
    title: 'Updated Title',
    description: 'Updated Description',
    priority: Priority.high,
    dueDate: DateTime(2026, 9, 1),
    status: TaskStatus.inProgress,
  );

  setUpAll(() {
    registerFallbackValue(task);
  });

  setUp(() {
    mockRepository = MockTaskRepository();
    usecase = UpdateTask(mockRepository);
  });

  test('calls TaskRepository.updateTask and returns success', () async {
    when(
      () => mockRepository.updateTask(any()),
    ).thenAnswer((_) async => Result.success(task));

    final result = await usecase(task);

    expect(result, Result.success(task));
    verify(() => mockRepository.updateTask(task)).called(1);
  });

  test('calls TaskRepository.updateTask and returns failure', () async {
    when(() => mockRepository.updateTask(any())).thenAnswer(
      (_) async => const Result.failure(Failure.server('Server error')),
    );

    final result = await usecase(task);

    expect(result, const Result<Task>.failure(Failure.server('Server error')));
    verify(() => mockRepository.updateTask(task)).called(1);
  });
}
